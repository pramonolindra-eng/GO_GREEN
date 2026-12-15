<?php

namespace App\Notifications;

use Illuminate\Auth\Notifications\ResetPassword as BaseResetPassword;
use Illuminate\Notifications\Messages\MailMessage;

class ResetPasswordNotification extends BaseResetPassword
{
    public function toMail($notifiable): MailMessage
    {
        return (new MailMessage)
            ->subject('Reset Password Go Green')
            ->greeting('Halo '.$notifiable->name.',')
            ->line('Kami menerima permintaan untuk mengatur ulang password akun Go Green kamu.')
            ->line('Masukkan kode berikut di halaman Reset Password aplikasi:')
            ->line('**'.$this->token.'**')
            ->line('Kode ini berlaku selama 60 menit. Abaikan email ini jika kamu tidak meminta reset password.')
            ->salutation('Salam hijau, Go Green');
    }
}
