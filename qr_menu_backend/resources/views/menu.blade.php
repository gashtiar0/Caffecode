@php($locale = app()->getLocale())
@php($newest = $products->filter(fn ($p) => $p->image && $p->image !== 'default.png')->sortByDesc('id')->first())
<!DOCTYPE html>
<html lang="{{ $locale === 'ku' ? 'ckb' : $locale }}" dir="{{ $locale === 'en' ? 'ltr' : 'rtl' }}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#F8F2EA">
    <title>{{ config('app.name') }} - {{ __('menu') }}</title>
    @include('partials.theme')
    <style>
        body { padding-bottom: 110px; }
        .wrap { max-width: 860px; margin: 0 auto; padding: 0 16px; }

        header { display: flex; align-items: center; justify-content: space-between; padding: 14px 0; }
        .brand { display: flex; align-items: center; gap: 8px; color: var(--green); font-weight: 800; font-size: 20px; }
        .langs { display: flex; background: var(--sand); border-radius: 99px; padding: 3px; }
        .langs a { padding: 5px 11px; border-radius: 99px; font-size: 13px; font-weight: 600; color: var(--text); text-decoration: none; }
        .langs a.active { background: var(--green); color: #fff; }

        .hero { position: relative; overflow: hidden; display: flex; align-items: center; background: linear-gradient(135deg, var(--green), var(--green-2)); color: #fff; border-radius: 26px; min-height: 200px; }
        .hero > div { flex: 1; padding: 24px; }
        .table-chip { display: inline-block; background: rgba(255,255,255,.14); border-radius: 99px; padding: 3px 14px; font-size: 14px; font-weight: 600; }
        .hero h1 { font-size: clamp(24px, 6.5vw, 36px); font-weight: 800; line-height: 1.4; margin: 10px 0 6px; text-wrap: balance; }
        .hero p { margin: 0; opacity: .85; font-size: 15px; }
        .hero-pic { flex: 0 0 38%; align-self: stretch; margin: 14px; background: var(--cream); border-radius: 18px; padding: 10px; color: var(--text); text-align: center; display: flex; flex-direction: column; justify-content: center; }
        .hero-pic small { color: #8A5E1F; font-weight: 700; font-size: 12px; }
        .hero-pic img { width: 100%; height: 110px; object-fit: contain; mix-blend-mode: multiply; }
        .hero-pic b { font-size: 14px; }

        .alert { background: #9F2D20; color: #fff; border-radius: 16px; padding: 14px 18px; margin-top: 14px; font-weight: 600; }
        .success { display: flex; gap: 14px; align-items: center; background: var(--card); border: 2px solid var(--green-2); border-radius: 20px; padding: 16px; margin-top: 14px; }
        .success .tick { flex: none; width: 44px; height: 44px; border-radius: 50%; background: var(--green); color: #fff; display: grid; place-items: center; font-size: 22px; }
        .success b { color: var(--green); font-size: 17px; } .success span { display: block; color: var(--muted); font-size: 14px; }

        .bar { display: flex; align-items: center; gap: 14px; margin: 22px 0 14px; }
        .bar h2 { margin: 0; color: var(--green); font-size: 24px; font-weight: 800; }
        .bar input { flex: 1; min-width: 0; background: var(--card); border: 1px solid var(--sand); border-radius: 99px; padding: 10px 18px; font-size: 16px; }

        .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(155px, 1fr)); gap: 14px; }
        .card { background: var(--card); border-radius: 22px; padding: 8px; box-shadow: 0 6px 18px rgba(31,61,46,.07); display: flex; flex-direction: column; }
        .pic { background: var(--sand); border-radius: 16px; height: 135px; padding: 8px; }
        .pic img { width: 100%; height: 100%; object-fit: contain; mix-blend-mode: multiply; display: block; }
        .card h3 { margin: 10px 6px 0; font-size: 16px; font-weight: 700; line-height: 1.5; overflow-wrap: anywhere; }
        .foot { display: flex; align-items: center; justify-content: space-between; gap: 4px; padding: 4px 6px 6px; margin-top: auto; min-height: 50px; }
        .price { font-weight: 800; color: var(--green); font-size: 16px; white-space: nowrap; } .price small { font-weight: 500; color: var(--muted); font-size: 12px; }
        .card:has(.qty.on) .price small { display: none; }
        .qty { user-select: none; touch-action: manipulation; display: flex; align-items: center; background: var(--sand); border-radius: 99px; }
        .round { width: 36px; height: 36px; border-radius: 50%; background: var(--green); color: #fff; font-size: 22px; line-height: 1; display: grid; place-items: center; }
        .qty .minus { background: transparent; color: var(--green); }
        .qty output { min-width: 18px; text-align: center; font-weight: 800; }
        .qty:not(.on) .minus, .qty:not(.on) output { display: none; }
        .empty { text-align: center; color: var(--muted); padding: 40px 0; }

        .cart-bar { position: fixed; inset-inline: 0; bottom: 0; padding: 12px 16px calc(12px + env(safe-area-inset-bottom)); background: linear-gradient(transparent, var(--cream) 35%); }
        .cart-bar button { width: 100%; max-width: 828px; margin: 0 auto; display: flex; justify-content: space-between; align-items: center; background: var(--green); color: #fff; border-radius: 99px; padding: 15px 22px; font-weight: 700; box-shadow: 0 10px 24px rgba(31,61,46,.3); }
        .cart-bar i { font-style: normal; background: var(--gold); color: #1b1206; border-radius: 99px; padding: 0 9px; margin-inline-end: 8px; }

        dialog { border: 0; width: 100%; max-width: 560px; margin: auto auto 0; background: var(--cream); color: var(--text); border-radius: 28px 28px 0 0; padding: 20px 20px calc(20px + env(safe-area-inset-bottom)); max-height: 88dvh; }
        dialog::backdrop { background: rgba(20,32,25,.55); }
        .sheet-head { display: flex; justify-content: space-between; align-items: center; } .sheet-head h2 { margin: 0; color: var(--green); }
        .close { background: var(--sand); width: 38px; height: 38px; border-radius: 50%; font-size: 20px; }
        .line { display: flex; align-items: center; gap: 10px; padding: 10px 0; border-bottom: 1px solid var(--sand); } .line b { flex: 1; }
        dialog textarea { width: 100%; margin: 14px 0; background: var(--card); border: 1px solid var(--sand); border-radius: 16px; padding: 12px 16px; font-size: 16px; resize: vertical; }
        .total { display: flex; justify-content: space-between; font-size: 18px; font-weight: 800; color: var(--green); margin-bottom: 14px; }
        .send { width: 100%; background: var(--green); color: #fff; border-radius: 99px; padding: 15px; font-weight: 800; font-size: 17px; } .send:disabled { opacity: .5; }
        [hidden] { display: none !important; }
    </style>
</head>
<body>
<div class="wrap">
    <header>
        <div class="brand">@include('partials.logo') {{ config('app.name') }}</div>
        <nav class="langs">
            @foreach(['ku' => 'کوردی', 'ar' => 'عربي', 'en' => 'EN'] as $code => $label)
                <a href="/lang/{{ $code }}" @class(['active' => $locale === $code])>{{ $label }}</a>
            @endforeach
        </nav>
    </header>

    <section class="hero">
        <div>
            <span class="table-chip">{{ __('table') }} {{ $table->table_number }}</span>
            <h1>{{ __('hero_title') }}</h1>
            <p>{{ __('hero_text') }}</p>
        </div>
        @if($newest)
            <div class="hero-pic">
                <small>{{ __('new_item') }}</small>
                <img src="{{ $newest->image_url }}" alt="">
                <b>{{ $newest->name }}</b>
            </div>
        @endif
    </section>

    @if(session('success'))
        <div class="success" role="status"><div class="tick">✓</div><div><b>{{ __('success_msg') }}</b><span>{{ __('success_text') }}</span></div></div>
    @endif
    @if(session('error'))
        <div class="alert" role="alert">{{ __(session('error')) }}</div>
    @endif

    <div class="bar">
        <h2>{{ __('menu') }}</h2>
        @if($products->count() > 6)
            <input id="search" type="search" placeholder="{{ __('search') }}" aria-label="{{ __('search') }}">
        @endif
    </div>

    <main class="grid">
        @foreach($products as $product)
            <article class="card" data-id="{{ $product->id }}" data-name="{{ $product->name }}" data-price="{{ (float) $product->price }}">
                <div class="pic"><img src="{{ $product->image_url }}" alt="" loading="lazy"></div>
                <h3>{{ $product->name }}</h3>
                <div class="foot">
                    <span class="price">{{ number_format($product->price) }} <small>{{ __('currency') }}</small></span>
                    <div class="qty">
                        <button type="button" class="round minus" onclick="change({{ $product->id }}, -1)" aria-label="-">−</button>
                        <output>0</output>
                        <button type="button" class="round plus" onclick="change({{ $product->id }}, 1)" aria-label="{{ __('add') }} {{ $product->name }}">+</button>
                    </div>
                </div>
            </article>
        @endforeach
    </main>
    <p class="empty" id="empty" @if($products->isNotEmpty()) hidden @endif>{{ $products->isEmpty() ? __('empty_menu') : __('no_results') }}</p>
</div>

<div class="cart-bar" id="cart-bar" hidden>
    <button type="button" onclick="sheet.showModal()">
        <span><i id="cart-count">0</i>{{ __('view_cart') }}</span>
        <span><span class="cart-total">0</span> {{ __('currency') }}</span>
    </button>
</div>

<dialog id="sheet" aria-label="{{ __('your_order') }}">
    <div class="sheet-head"><h2>{{ __('your_order') }}</h2><button type="button" class="close" onclick="sheet.close()" aria-label="×">×</button></div>
    <div id="lines"></div>
    <form id="main-order-form" action="{{ route('order.submit', $table) }}" method="POST">
        @csrf
        <input type="hidden" name="cart_data" id="cart-data-input">
        <textarea name="note" rows="2" maxlength="500" placeholder="{{ __('note_placeholder') }}" aria-label="{{ __('note_placeholder') }}"></textarea>
        <div class="total"><span>{{ __('total') }}</span><span><span class="cart-total">0</span> {{ __('currency') }}</span></div>
        <button type="submit" class="send" id="submit-btn">{{ __('order_btn') }}</button>
    </form>
</dialog>

<script>
    // گەڕانەوە بە دوگمەی Back: لاپەڕەکە نوێ بکەرەوە با سەبەتەی کۆن نەمێنێت
    addEventListener('pageshow', e => { if (e.persisted) location.reload(); });

    const $ = id => document.getElementById(id);
    const sheet = $('sheet');
    const cards = [...document.querySelectorAll('.card')];
    const byId = Object.fromEntries(cards.map(c => [c.dataset.id, c]));
    const cart = {};

    function change(id, by) {
        cart[id] = Math.min(50, Math.max(0, (cart[id] || 0) + by));
        if (!cart[id]) delete cart[id];
        render();
    }

    function render() {
        let total = 0, count = 0;
        cards.forEach(card => {
            const qty = cart[card.dataset.id] || 0;
            total += qty * Number(card.dataset.price);
            count += qty;
            card.querySelector('output').textContent = qty;
            card.querySelector('.qty').classList.toggle('on', qty > 0);
        });
        document.querySelectorAll('.cart-total').forEach(el => el.textContent = total.toLocaleString('en'));
        $('cart-count').textContent = count;
        $('cart-bar').hidden = count === 0;
        if (!count && sheet.open) sheet.close();

        $('lines').replaceChildren(...Object.keys(cart).map(id => {
            const line = document.createElement('div');
            line.className = 'line';
            const name = document.createElement('b');
            name.textContent = byId[id].dataset.name;
            const qty = byId[id].querySelector('.qty').cloneNode(true);
            const price = document.createElement('span');
            price.className = 'price';
            price.textContent = (cart[id] * Number(byId[id].dataset.price)).toLocaleString('en');
            line.append(name, price, qty);
            return line;
        }));
    }

    $('search')?.addEventListener('input', e => {
        const term = e.target.value.trim().toLowerCase();
        cards.forEach(c => c.hidden = !c.dataset.name.toLowerCase().includes(term));
        $('empty').hidden = cards.some(c => !c.hidden);
    });

    sheet.addEventListener('click', e => { if (e.target === sheet) sheet.close(); });

    $('main-order-form').addEventListener('submit', () => {
        $('cart-data-input').value = JSON.stringify(Object.entries(cart).map(([id, qty]) => ({ id: Number(id), qty })));
        $('submit-btn').disabled = true; // با دوو جار دەستنان دوو داواکاری نەنێرێت
    });
</script>
</body>
</html>
