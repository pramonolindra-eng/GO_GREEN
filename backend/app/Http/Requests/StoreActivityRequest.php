<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Support\Carbon;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Validator;

class StoreActivityRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'photo' => ['required', 'image', 'mimes:jpg,jpeg,png,webp', 'max:5120', 'dimensions:min_width=640,min_height=640'],
            'category_id' => ['required', 'integer', Rule::exists('categories', 'id')->where('is_active', true)],
            'description' => ['required', 'string', 'min:10', 'max:200'],
            'weight_kg' => ['nullable', 'numeric', 'gt:0', 'max:1000'],
            'captured_at' => ['required', 'date', 'before_or_equal:now', 'after:'.now()->subMinutes(15)->toIso8601String()],
            'latitude' => ['required', 'numeric', 'between:-90,90'],
            'longitude' => ['required', 'numeric', 'between:-180,180'],
            'location_accuracy_m' => ['required', 'numeric', 'gt:0', 'lte:200'],
            'location_captured_at' => ['required', 'date', 'before_or_equal:now'],
        ];
    }

    public function withValidator(Validator $validator): void
    {
        $validator->after(function (Validator $validator): void {
            if (! $this->filled('captured_at') || ! $this->filled('location_captured_at')) {
                return;
            }

            try {
                $captureTime = Carbon::parse($this->input('captured_at'));
                $locationTime = Carbon::parse($this->input('location_captured_at'));
            } catch (\Throwable) {
                return;
            }

            if ($captureTime->diffInSeconds($locationTime) > 180) {
                $validator->errors()->add('location_captured_at', 'Lokasi harus diambil berdekatan dengan waktu foto.');
            }
        });
    }
}
