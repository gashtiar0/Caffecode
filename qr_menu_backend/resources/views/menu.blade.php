@php($locale = app()->getLocale())
@php($newest = $products->filter(fn ($p) => $p->image && $p->image !== 'default.png')->sortByDesc('id')->first())
@php($categories = collect(\App\Models\Product::CATEGORIES)->filter(fn ($c) => $products->contains('category', $c)))
<!DOCTYPE html>
<html lang="{{ $locale === 'ku' ? 'ckb' : $locale }}" dir="{{ $locale === 'en' ? 'ltr' : 'rtl' }}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">
    <meta name="theme-color" content="#1F3D2E">
    <title>{{ config('app.name') }} - {{ __('menu') }}</title>
    @include('partials.theme')
    <style>
        body { padding-bottom: calc(120px + env(safe-area-inset-bottom)); -webkit-tap-highlight-color: transparent; }
        [hidden] { display: none !important; }
        .wrap { max-width: 1000px; margin: 0 auto; padding: 0 18px; }

        /* سەردێڕی سەوز */
        .top { background: radial-gradient(120% 90% at 85% 0, #35664C 0, transparent 60%), var(--green); color: #fff; border-radius: 0 0 38px 38px; overflow: hidden; }
        header { display: flex; align-items: center; justify-content: space-between; padding: 16px 0 6px; }
        .brand { display: flex; align-items: center; gap: 8px; font-weight: 800; font-size: 20px; }
        .langs { display: flex; background: rgba(255,255,255,.12); border-radius: 99px; padding: 3px; }
        .langs a { padding: 6px 12px; border-radius: 99px; font-size: 13px; font-weight: 600; color: #fff; text-decoration: none; }
        .langs a.active { background: var(--cream); color: var(--green); }

        .hero { display: grid; grid-template-columns: 1fr minmax(130px, 40%); align-items: end; gap: 12px; padding-top: 12px; }
        .hero-text { padding: 10px 0 30px; align-self: center; }
        .chip { display: inline-block; border: 1px solid var(--gold); color: #F0CF9C; border-radius: 99px; padding: 3px 14px; font-size: 14px; font-weight: 700; }
        .hero h1 { font-size: clamp(25px, 7vw, 46px); font-weight: 800; line-height: 1.4; margin: 12px 0 6px; text-wrap: balance; }
        .hero p { margin: 0; color: #D5E0D9; font-size: 15px; }
        /* دەرگای کەوانەیی: وێنەی نوێترین بەرهەم */
        .arch { position: relative; background: var(--cream); color: var(--text); border-radius: 999px 999px 0 0; padding: 38px 10px 16px; text-align: center; max-width: 260px; width: 100%; justify-self: end; margin-inline-end: 8px; box-shadow: 0 0 0 7px rgba(192,138,62,.35); }
        .arch small { color: #8A5E1F; font-weight: 800; font-size: 12px; }
        .arch img { width: 100%; height: clamp(105px, 28vw, 170px); object-fit: contain; mix-blend-mode: multiply; display: block; }
        .arch b { font-size: 15px; }

        .notice { display: flex; gap: 14px; align-items: center; background: var(--card); border-radius: 24px; padding: 16px; margin-top: 18px; box-shadow: 0 8px 24px rgba(31,61,46,.1); }
        .notice i { flex: none; width: 46px; height: 46px; border-radius: 50%; background: var(--green); color: #fff; display: grid; place-items: center; }
        .notice b { color: var(--green); font-size: 17px; } .notice span { display: block; color: var(--muted); font-size: 14px; }
        .notice.bad i { background: #9F2D20; } .notice.bad b { color: #9F2D20; }

        .bar { display: flex; align-items: center; gap: 14px; padding-top: 24px; scroll-margin-top: 0; }
        .bar h2 { margin: 0; color: var(--green); font-size: 26px; font-weight: 800; }
        .search { flex: 1; min-width: 0; display: flex; align-items: center; gap: 8px; background: var(--card); border: 1px solid var(--sand); border-radius: 99px; padding: 0 16px; color: var(--muted); }
        .search:focus-within { border-color: var(--green); }
        .search input { flex: 1; min-width: 0; border: 0; background: none; padding: 11px 0; font-size: 16px; outline: 0; color: var(--text); }

        .cats { position: sticky; top: 0; z-index: 5; background: var(--cream); display: flex; gap: 8px; overflow-x: auto; scrollbar-width: none; margin: 8px -18px 8px; padding: 10px 18px; }
        .cats::-webkit-scrollbar { display: none; }
        .cats button { flex: none; background: var(--card); border: 1px solid var(--sand); border-radius: 99px; padding: 8px 20px; font-weight: 700; font-size: 15px; transition: background .2s, color .2s; }
        .cats button[aria-pressed=true] { background: var(--green); border-color: var(--green); color: #fff; }

        .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(155px, 1fr)); gap: 16px; }
        .card { position: relative; background: var(--card); border-radius: 26px; padding: 8px; box-shadow: 0 8px 22px rgba(31,61,46,.08); display: flex; flex-direction: column; transition: box-shadow .2s; }
        .card:has(.qty.on) { box-shadow: 0 0 0 2px var(--gold), 0 8px 22px rgba(31,61,46,.1); }
        .pic { background: linear-gradient(#F4ECE1, var(--sand)); border-radius: 20px; height: 150px; padding: 10px; }
        .pic img { width: 100%; height: 100%; object-fit: contain; mix-blend-mode: multiply; display: block; }
        .heart { position: absolute; top: 14px; inset-inline-end: 14px; width: 38px; height: 38px; border-radius: 50%; background: var(--card); color: var(--green); display: grid; place-items: center; box-shadow: 0 3px 8px rgba(31,61,46,.15); }
        .heart[aria-pressed=true] { color: #B23A2A; } .heart[aria-pressed=true] svg { fill: currentColor; }
        .card h3 { margin: 10px 6px 0; font-size: 16px; font-weight: 700; line-height: 1.5; overflow-wrap: anywhere; }
        .foot { display: flex; align-items: center; justify-content: space-between; gap: 4px; padding: 4px 6px 6px; margin-top: auto; min-height: 50px; }
        .price { font-weight: 800; color: var(--green); font-size: 16px; white-space: nowrap; } .price small { font-weight: 500; color: var(--muted); font-size: 12px; }
        .card:has(.qty.on) .price small { display: none; }
        .qty { user-select: none; touch-action: manipulation; display: flex; align-items: center; background: var(--sand); border-radius: 99px; }
        .round { width: 38px; height: 38px; border-radius: 50%; background: var(--green); color: #fff; font-size: 22px; line-height: 1; display: grid; place-items: center; transition: transform .15s; } .round:active { transform: scale(.88); }
        .qty .minus { background: transparent; color: var(--green); }
        .qty output { min-width: 16px; text-align: center; font-weight: 800; }
        .qty:not(.on) .minus, .qty:not(.on) output { display: none; }
        .empty { text-align: center; color: var(--muted); padding: 50px 20px; max-width: 34ch; margin: 0 auto; }

        /* ناڤیگەیشنی مەلەوان */
        .nav { position: fixed; z-index: 10; inset-inline: 16px; bottom: calc(14px + env(safe-area-inset-bottom)); max-width: 460px; margin: 0 auto; display: flex; gap: 4px; background: var(--green); border-radius: 99px; padding: 7px; box-shadow: 0 14px 34px rgba(20,40,30,.38); }
        .nav button { flex: 1 1 0; min-width: 0; height: 52px; display: flex; align-items: center; justify-content: center; gap: 7px; border-radius: 99px; background: transparent; color: #C9D6CE; font-weight: 700; font-size: 14px; white-space: nowrap; transition: flex-grow .3s, background .3s, color .3s; }
        .nav button span { display: none; }
        .nav button.active { flex-grow: 2.1; background: var(--cream); color: var(--green); } .nav button.active span { display: inline; }
        .nav #nav-cart.full { flex-grow: 2.1; background: var(--gold); color: #1b1206; } .nav #nav-cart.full .sum { display: inline; font-weight: 800; }
        .nav #nav-cart em { display: none; } .nav #nav-cart.full em { display: grid; place-items: center; font-style: normal; background: #1b1206; color: #fff; min-width: 22px; height: 22px; border-radius: 99px; font-size: 13px; padding: 0 6px; }

        .nav #nav-cart.full svg { display: none; }
        dialog { border: 0; width: 100%; max-width: 560px; margin: auto auto 0; background: var(--cream); color: var(--text); border-radius: 34px 34px 0 0; padding: 12px 20px calc(20px + env(safe-area-inset-bottom)); max-height: 88dvh; }
        dialog::backdrop { background: rgba(20,32,25,.6); }
        .grab { width: 44px; height: 5px; border-radius: 9px; background: #D8CAB8; margin: 0 auto 12px; }
        .sheet-head { display: flex; justify-content: space-between; align-items: center; } .sheet-head h2 { margin: 0; color: var(--green); font-weight: 800; }
        .close { background: var(--sand); width: 40px; height: 40px; border-radius: 50%; display: grid; place-items: center; }
        .line { display: flex; align-items: center; gap: 12px; background: var(--card); border-radius: 20px; padding: 8px; margin-top: 10px; }
        .line img { flex: none; width: 54px; height: 54px; object-fit: contain; background: var(--sand); border-radius: 14px; padding: 4px; } .line div:nth-child(2) { flex: 1; min-width: 0; line-height: 1.45; } .line b { display: block; }
        dialog textarea { width: 100%; margin: 14px 0; background: var(--card); border: 1px solid var(--sand); border-radius: 20px; padding: 12px 16px; font-size: 16px; resize: none; }
        .total { display: flex; justify-content: space-between; align-items: baseline; font-size: 16px; font-weight: 700; margin-bottom: 14px; } .total strong { font-size: 24px; font-weight: 800; color: var(--green); }
        .send { width: 100%; background: var(--green); color: #fff; border-radius: 99px; padding: 16px; font-weight: 800; font-size: 17px; } .send:disabled { opacity: .5; }

        @media (min-width: 760px) { .grid { grid-template-columns: repeat(auto-fill, minmax(210px, 1fr)); gap: 20px; } .pic { height: 190px; } }
        @media (prefers-reduced-motion: no-preference) {
            html { scroll-behavior: smooth; }
            .logo path[stroke] { animation: steam 2.6s ease-in-out infinite; } @keyframes steam { 50% { transform: translateY(-2px); opacity: .5; } }
            dialog[open] { animation: up .28s ease-out; } @keyframes up { from { transform: translateY(60px); opacity: 0; } }
        }
    </style>
</head>
<body>
<svg hidden>
    <defs>
        <g id="i-home"><path d="M4 11 12 4l8 7v8a1 1 0 0 1-1 1h-4v-6H9v6H5a1 1 0 0 1-1-1z"/></g>
        <g id="i-menu"><path d="M5 9h12v5a5 5 0 0 1-5 5h-2a5 5 0 0 1-5-5zM17 10h1.500a2.500 2.500 0 0 1 0 5H17M9 6V4M13 6V4"/></g>
        <g id="i-heart"><path d="M12 20S4 15 4 9.500A4.300 4.300 0 0 1 12 7a4.300 4.300 0 0 1 8 2.500C20 15 12 20 12 20z"/></g>
        <g id="i-cart"><path d="M6 8h12l1 12H5zM9 8V7a3 3 0 0 1 6 0v1"/></g>
        <g id="i-search"><circle cx="11" cy="11" r="6"/><path d="m16 16 4 4"/></g>
        <g id="i-check"><path d="m5 13 4 4L19 7"/></g>
        <g id="i-x"><path d="M6 6l12 12M18 6 6 18"/></g>
    </defs>
</svg>
@php($icon = fn ($name, $size = 23) => new \Illuminate\Support\HtmlString("<svg width=\"$size\" height=\"$size\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\"><use href=\"#i-$name\"/></svg>"))

<div class="top" id="top">
    <div class="wrap">
        <header>
            <div class="brand">@include('partials.logo') {{ config('app.name') }}</div>
            <nav class="langs">
                @foreach(['ku' => 'کوردی', 'ar' => 'عربي', 'en' => 'EN'] as $code => $label)
                    <a href="/lang/{{ $code }}" @class(['active' => $locale === $code])>{{ $label }}</a>
                @endforeach
            </nav>
        </header>
        <section class="hero" id="hero">
            <div class="hero-text">
                <span class="chip">{{ __('table') }} {{ $table->table_number }}</span>
                <h1>{{ __('hero_title') }}</h1>
                <p>{{ __('hero_text') }}</p>
            </div>
            @if($newest)
                <div class="arch">
                    <small>{{ __('new_item') }}</small>
                    <img src="{{ $newest->image_url }}" alt="">
                    <b>{{ $newest->name }}</b>
                </div>
            @endif
        </section>
    </div>
</div>

<div class="wrap">
    @if(session('success'))
        <div class="notice" role="status"><i>{{ $icon('check') }}</i><div><b>{{ __('success_msg') }}</b><span>{{ __('success_text') }}</span></div></div>
    @endif
    @if(session('error'))
        <div class="notice bad" role="alert"><i>{{ $icon('x') }}</i><div><b>{{ __(session('error')) }}</b></div></div>
    @endif

    <div class="bar" id="menu">
        <h2 id="title">{{ __('menu') }}</h2>
        <label class="search">{{ $icon('search', 20) }}<input id="search" type="search" placeholder="{{ __('search') }}" aria-label="{{ __('search') }}"></label>
    </div>

    @if($categories->count() > 1)
        <div class="cats" id="cats">
            <button type="button" data-cat="" aria-pressed="true">{{ __('cat_all') }}</button>
            @foreach($categories as $category)
                <button type="button" data-cat="{{ $category }}" aria-pressed="false">{{ __('cat_'.$category) }}</button>
            @endforeach
        </div>
    @else
        <div style="height: 16px"></div>
    @endif

    <main class="grid">
        @foreach($products as $product)
            <article class="card" data-id="{{ $product->id }}" data-name="{{ $product->name }}" data-price="{{ (float) $product->price }}" data-cat="{{ $product->category }}">
                <div class="pic"><img src="{{ $product->image_url }}" alt="" loading="lazy"></div>
                <button type="button" class="heart" aria-pressed="false" aria-label="{{ __('favorite') }}: {{ $product->name }}">{{ $icon('heart', 20) }}</button>
                <h3>{{ $product->name }}</h3>
                <div class="foot">
                    <span class="price">{{ number_format($product->price) }} <small>{{ __('currency') }}</small></span>
                    <div class="qty">
                        <button type="button" class="round minus" onclick="change({{ $product->id }}, -1)" aria-label="− {{ $product->name }}">&minus;</button>
                        <output>0</output>
                        <button type="button" class="round plus" onclick="change({{ $product->id }}, 1)" aria-label="{{ __('add') }} {{ $product->name }}">+</button>
                    </div>
                </div>
            </article>
        @endforeach
    </main>
    <p class="empty" id="empty" hidden></p>
</div>

<nav class="nav" aria-label="{{ __('menu') }}">
    <button type="button" id="nav-home" class="active" aria-label="{{ __('nav_home') }}">{{ $icon('home') }}<span>{{ __('nav_home') }}</span></button>
    <button type="button" id="nav-menu" aria-label="{{ __('menu') }}">{{ $icon('menu') }}<span>{{ __('menu') }}</span></button>
    <button type="button" id="nav-fav" aria-label="{{ __('nav_favorites') }}">{{ $icon('heart') }}<span>{{ __('nav_favorites') }}</span></button>
    <button type="button" id="nav-cart" aria-label="{{ __('nav_cart') }}">{{ $icon('cart') }}<em class="cart-count">0</em><span class="sum cart-total">0</span></button>
</nav>

<dialog id="sheet" aria-label="{{ __('your_order') }}">
    <div class="grab"></div>
    <div class="sheet-head"><h2>{{ __('your_order') }}</h2><button type="button" class="close" onclick="sheet.close()" aria-label="×">{{ $icon('x', 20) }}</button></div>
    <p class="empty" id="cart-empty">{{ __('empty_cart') }}</p>
    <div id="lines"></div>
    <form id="main-order-form" action="{{ route('order.submit', $table) }}" method="POST" hidden>
        @csrf
        <input type="hidden" name="cart_data" id="cart-data-input">
        <textarea name="note" rows="2" maxlength="500" placeholder="{{ __('note_placeholder') }}" aria-label="{{ __('note_placeholder') }}"></textarea>
        <div class="total"><span>{{ __('total') }}</span><span><strong class="cart-total">0</strong> {{ __('currency') }}</span></div>
        <button type="submit" class="send" id="submit-btn">{{ __('order_btn') }}</button>
    </form>
</dialog>

<script>
    // گەڕانەوە بە دوگمەی Back: لاپەڕەکە نوێ بکەرەوە با سەبەتەی کۆن نەمێنێت
    addEventListener('pageshow', e => { if (e.persisted) location.reload(); });

    const T = {{ Illuminate\Support\Js::from(['menu' => __('menu'), 'fav' => __('nav_favorites'), 'emptyMenu' => __('empty_menu'), 'noResults' => __('no_results'), 'noFav' => __('no_favorites')]) }};
    const $ = id => document.getElementById(id);
    const sheet = $('sheet');
    const cards = [...document.querySelectorAll('.card')];
    const byId = Object.fromEntries(cards.map(c => [c.dataset.id, c]));
    const cart = {};
    let view = 'home', category = '';

    // دڵخوازەکان تەنها لەم مۆبایلەدا پاشەکەوت دەکرێن
    let favorites = new Set();
    try { favorites = new Set(JSON.parse(localStorage.getItem('favorites') || '[]')); } catch {}

    function filter() {
        const term = $('search').value.trim().toLowerCase();
        cards.forEach(c => c.hidden = !(c.dataset.name.toLowerCase().includes(term)
            && (!category || c.dataset.cat === category)
            && (view !== 'fav' || favorites.has(c.dataset.id))));
        $('empty').hidden = cards.some(c => !c.hidden);
        $('empty').textContent = !cards.length ? T.emptyMenu : view === 'fav' && !favorites.size ? T.noFav : T.noResults;
    }

    function mark(name) {
        ['home', 'menu', 'fav'].forEach(n => $('nav-' + n).classList.toggle('active', n === name));
    }

    function go(name) {
        view = name;
        mark(name);
        $('hero').hidden = name === 'fav';
        $('title').textContent = name === 'fav' ? T.fav : T.menu;
        setCategory('');
        scrollTo({ top: name === 'menu' ? $('menu').offsetTop : 0 });
    }

    function setCategory(value) {
        category = value;
        document.querySelectorAll('.cats button').forEach(b => b.setAttribute('aria-pressed', b.dataset.cat === value));
        filter();
    }

    $('nav-home').onclick = () => go('home');
    $('nav-menu').onclick = () => go('menu');
    $('nav-fav').onclick = () => go('fav');
    $('nav-cart').onclick = () => sheet.showModal();
    $('search').addEventListener('input', filter);
    $('cats')?.addEventListener('click', e => { if (e.target.dataset.cat !== undefined) setCategory(e.target.dataset.cat); });
    addEventListener('scroll', () => { if (view !== 'fav') mark(scrollY >= $('menu').offsetTop - 80 ? 'menu' : 'home'); }, { passive: true });

    cards.forEach(card => {
        const heart = card.querySelector('.heart'), id = card.dataset.id;
        heart.setAttribute('aria-pressed', favorites.has(id));
        heart.onclick = () => {
            favorites.has(id) ? favorites.delete(id) : favorites.add(id);
            heart.setAttribute('aria-pressed', favorites.has(id));
            try { localStorage.setItem('favorites', JSON.stringify([...favorites])); } catch {}
            if (view === 'fav') filter();
        };
    });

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
        document.querySelector('.cart-count').textContent = count;
        $('nav-cart').classList.toggle('full', count > 0);
        $('main-order-form').hidden = count === 0;
        $('cart-empty').hidden = count > 0;

        $('lines').replaceChildren(...Object.keys(cart).map(id => {
            const line = document.createElement('div');
            line.className = 'line';
            const img = byId[id].querySelector('.pic img').cloneNode();
            img.loading = 'eager';
            const text = document.createElement('div');
            const name = document.createElement('b');
            name.textContent = byId[id].dataset.name;
            const price = document.createElement('span');
            price.className = 'price';
            price.textContent = (cart[id] * Number(byId[id].dataset.price)).toLocaleString('en');
            text.append(name, price);
            line.append(img, text, byId[id].querySelector('.qty').cloneNode(true));
            return line;
        }));
    }

    sheet.addEventListener('click', e => { if (e.target === sheet) sheet.close(); });
    $('main-order-form').addEventListener('submit', () => {
        $('cart-data-input').value = JSON.stringify(Object.entries(cart).map(([id, qty]) => ({ id: Number(id), qty })));
        $('submit-btn').disabled = true; // با دوو جار دەستنان دوو داواکاری نەنێرێت
    });
    filter();
</script>
</body>
</html>
