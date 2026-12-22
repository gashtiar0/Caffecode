<?php

use App\Models\Product;
use App\Models\Table;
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

// ئەم دوو فەرمانە لەلایەن start.bat ـەوە بەکاردەهێنرێن
Artisan::command('cafe:env {url}', function (string $url) {
    $path = base_path('.env');
    $env = file_get_contents($path);
    // use (&$env): دوای هەر گۆڕانێک نرخی نوێ دەخوێنێتەوە
    $get = function (string $key) use (&$env) {
        return preg_match("/^{$key}=(.*)$/m", $env, $m) ? trim($m[1], " \t\r\"'") : null;
    };
    $set = function (string $key, string $value) use (&$env) {
        $line = "{$key}={$value}";
        $env = preg_match("/^{$key}=.*$/m", $env)
            ? preg_replace_callback("/^{$key}=.*$/m", fn () => $line, $env)
            : rtrim($env)."\n{$line}\n";
    };

    // دۆمەینێکی ڕاستەقینە ناگۆڕدرێت، تەنها ناونیشانی ناو تۆڕی ماڵەوە/کافێ
    $host = (string) parse_url((string) $get('APP_URL'), PHP_URL_HOST);
    $isLocal = $host === '' || $host === 'localhost'
        || (filter_var($host, FILTER_VALIDATE_IP) && ! filter_var($host, FILTER_VALIDATE_IP, FILTER_FLAG_NO_PRIV_RANGE | FILTER_FLAG_NO_RES_RANGE));
    if ($isLocal) {
        $set('APP_URL', $url);
    }

    if (! $get('APP_KEY')) {
        $set('APP_KEY', 'base64:'.base64_encode(random_bytes(32)));
    }

    // MySQL تەنها ئەگەر بەڕاستی ئیش بکات دەمێنێتەوە، ئەگەر نا SQLite
    if ($get('DB_CONNECTION') === 'mysql') {
        try {
            new PDO(
                "mysql:host={$get('DB_HOST')};port={$get('DB_PORT')};dbname={$get('DB_DATABASE')}",
                $get('DB_USERNAME'), $get('DB_PASSWORD'), [PDO::ATTR_TIMEOUT => 3]
            );
        } catch (Throwable) {
            $this->warn('MySQL is not available, using SQLite.');
            $set('DB_CONNECTION', 'sqlite');
        }
    }
    if ($get('DB_CONNECTION') === 'sqlite') {
        $file = $get('DB_DATABASE');
        if ($file === null || ! is_file($file)) {
            $env = preg_replace('/^DB_DATABASE=/m', '# DB_DATABASE=', $env);
            touch(database_path('database.sqlite'));
        }
    }

    file_put_contents($path, $env);
    $this->info('Settings ready: '.$get('APP_URL'));
})->purpose('Prepare .env for the local network');

Artisan::command('cafe:ready', function () {
    if (Table::doesntExist()) {
        $this->callSilently('db:seed', ['--force' => true]);
    }

    // مینیوی نموونە، تەنها ئەگەر هەرگیز هیچ بەرهەمێک نەبووبێت
    if (Product::withTrashed()->doesntExist()) {
        foreach ([
            ['چای', 1000, 'tea', 'hot'], ['کاپۆچینۆ', 3000, 'cappuccino', 'hot'], ['لاتێ', 3500, 'latte', 'hot'],
            ['سمووزی', 4000, 'smoothie', 'cold'], ['میلکشەیک', 4500, 'milkshake', 'cold'], ['ئایسکرێم', 4000, 'icecream', 'dessert'],
            ['کێکی فراولە', 4500, 'cake', 'dessert'], ['کرێپ', 5000, 'crepe', 'dessert'], ['وافڵ', 5500, 'waffle', 'dessert'],
        ] as [$name, $price, $image, $category]) {
            Product::create(['name' => $name, 'price' => $price, 'category' => $category, 'image' => "demo-{$image}.webp"]);
        }
    }

    if ($admin = User::first()) {
        $this->info("Admin account: {$admin->email}");

        return 0;
    }

    $this->info('Create the admin account (you will log in to the app with it).');
    while (User::doesntExist()) {
        $email = getenv('CAFE_ADMIN_EMAIL') ?: (string) $this->ask('Email');
        if ($password = getenv('CAFE_ADMIN_PASSWORD')) {
            User::create(['name' => 'Admin', 'email' => $email, 'password' => $password]);
        } else {
            $this->call('admin:create', ['email' => trim($email)]);
        }
    }

    return 0;
})->purpose('Create the first tables and the admin account');
