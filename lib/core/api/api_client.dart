import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'api_exception.dart';

/// Metadata pagination dari response Laravel.
class PaginationMeta {
  const PaginationMeta({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
  });

  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;

  bool get hasMore => currentPage < lastPage;

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
      perPage: (json['per_page'] as num?)?.toInt() ?? 20,
      total: (json['total'] as num?)?.toInt() ?? 0,
      lastPage: (json['last_page'] as num?)?.toInt() ?? 1,
    );
  }
}

/// Hasil response envelope `{ success, message, data, meta }`.
class ApiResponse {
  const ApiResponse({
    required this.data,
    this.message,
    this.meta,
  });

  final dynamic data;
  final String? message;
  final PaginationMeta? meta;
}

/// Client HTTP berbasis `package:http` untuk berkomunikasi dengan Go Green API.
class ApiClient {
  ApiClient({
    String? baseUrl,
    http.Client? httpClient,
    Duration? timeout,
    String? Function()? tokenProvider,
  })  : baseUrl = _stripTrailingSlash(baseUrl ?? ApiConfig.baseUrl),
        _client = httpClient ?? http.Client(),
        _ownsClient = httpClient == null,
        _timeout = timeout ?? ApiConfig.timeout,
        _tokenProvider = tokenProvider;

  final String baseUrl;
  final http.Client _client;
  final bool _ownsClient;
  final Duration _timeout;
  String? Function()? _tokenProvider;

  String? _token;

  String? get token => _token ?? _tokenProvider?.call();

  void setToken(String? value) {
    _token = value;
  }

  void setTokenProvider(String? Function()? provider) {
    _tokenProvider = provider;
  }

  Uri buildUri(String path, [Map<String, dynamic>? query]) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final raw = Uri.parse('$baseUrl$normalizedPath');
    if (query == null || query.isEmpty) return raw;

    final filtered = <String, String>{};
    for (final entry in query.entries) {
      if (entry.value != null && '${entry.value}'.isNotEmpty) {
        filtered[entry.key] = '${entry.value}';
      }
    }
    return raw.replace(queryParameters: filtered.isEmpty ? null : filtered);
  }

  Map<String, String> _headers({bool includeJsonContentType = true}) {
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (includeJsonContentType) {
      headers['Content-Type'] = 'application/json';
    }
    final currentToken = token;
    if (currentToken != null && currentToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $currentToken';
    }
    return headers;
  }

  Future<ApiResponse> get(
    String path, {
    Map<String, dynamic>? query,
  }) {
    return _send(() => _client.get(
          buildUri(path, query),
          headers: _headers(includeJsonContentType: false),
        ));
  }

  Future<ApiResponse> post(
    String path, {
    Map<String, dynamic>? body,
  }) {
    return _send(() => _client.post(
          buildUri(path),
          headers: _headers(),
          body: body == null ? null : jsonEncode(body),
        ));
  }

  Future<ApiResponse> patch(
    String path, {
    Map<String, dynamic>? body,
  }) {
    return _send(() => _client.patch(
          buildUri(path),
          headers: _headers(),
          body: body == null ? null : jsonEncode(body),
        ));
  }

  Future<ApiResponse> delete(String path) {
    return _send(() => _client.delete(
          buildUri(path),
          headers: _headers(includeJsonContentType: false),
        ));
  }

  Future<ApiResponse> postMultipart(
    String path, {
    required Map<String, String> fields,
    required String fileField,
    required List<int> fileBytes,
    required String filename,
  }) {
    return _send(() async {
      final request = http.MultipartRequest('POST', buildUri(path));
      request.headers.addAll(_headers(includeJsonContentType: false));
      request.fields.addAll(fields);
      request.files.add(
        http.MultipartFile.fromBytes(
          fileField,
          fileBytes,
          filename: filename,
        ),
      );
      final streamed = await _client.send(request);
      return http.Response.fromStream(streamed);
    });
  }

  Future<ApiResponse> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(_timeout);
    } on TimeoutException {
      throw const ApiException(
        message: 'Koneksi ke server habis waktu. Coba lagi.',
        isNetworkError: true,
      );
    } on SocketException {
      throw const ApiException(
        message: 'Tidak dapat terhubung ke server. Periksa koneksi internet.',
        isNetworkError: true,
      );
    } on http.ClientException catch (error) {
      throw ApiException(
        message: 'Gagal terhubung ke server: ${error.message}',
        isNetworkError: true,
      );
    }

    if (response.statusCode == 204 || response.body.trim().isEmpty) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return const ApiResponse(data: null);
      }
      throw ApiException.fromResponse(response.statusCode, null);
    }

    Map<String, dynamic>? decoded;
    try {
      final raw = jsonDecode(response.body);
      if (raw is Map<String, dynamic>) {
        decoded = raw;
      } else if (raw is Map) {
        decoded = Map<String, dynamic>.from(raw);
      }
    } on FormatException {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        throw const ApiException(
          message: 'Format respons server tidak valid.',
        );
      }
      throw ApiException.fromResponse(response.statusCode, null);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromResponse(response.statusCode, decoded);
    }

    if (decoded == null) {
      return const ApiResponse(data: null);
    }

    final success = decoded['success'];
    if (success is bool && !success) {
      throw ApiException.fromResponse(response.statusCode, decoded);
    }

    final rawMeta = decoded['meta'];
    final meta = rawMeta is Map
        ? PaginationMeta.fromJson(Map<String, dynamic>.from(rawMeta))
        : null;

    return ApiResponse(
      data: decoded.containsKey('data') ? decoded['data'] : decoded,
      message: decoded['message'] as String?,
      meta: meta,
    );
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }

  static String _stripTrailingSlash(String value) =>
      value.endsWith('/') ? value.substring(0, value.length - 1) : value;
}
