<?php

use App\Models\User;
use Illuminate\Support\Facades\Artisan;

// دروستکردنی هەژماری بەڕێوەبەر، یان گۆڕینی پاسوۆردەکەی
Artisan::command('admin:create {email}', function (string $email) {
    if (! filter_var($email, FILTER_VALIDATE_EMAIL)) {
        $this->error('Invalid email address.');

        return 1;
    }

    $password = (string) $this->secret('Password (at least 8 characters)');
    if (mb_strlen($password) < 8) {
        $this->error('Password must be at least 8 characters.');

        return 1;
    }

    $user = User::updateOrCreate(['email' => $email], ['name' => 'Admin', 'password' => $password]);
    $user->tokens()->delete();
    $this->info("Admin ready: {$email}");

    return 0;
})->purpose('Create the cafe admin account or reset its password');
