<!DOCTYPE html>
<html lang="{{ app()->getLocale() }}" dir="{{ app()->getLocale() == 'en' ? 'ltr' : 'rtl' }}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Menu</title>
    <style>
        body { 
            font-family: tahoma, sans-serif; 
            background-color: #F7F3EB; 
            padding: 15px; 
            color: #4E342E; 
            padding-bottom: 160px; /* Added so the large floating cart doesn't cover the products */
            position: relative; 
            overflow-x: hidden; 
        }
        
        /* --- Coffee Bean Background Decorations --- */
        .bg-decor {
            position: fixed; 
            z-index: -1; 
            pointer-events: none; 
            mix-blend-mode: multiply; 
        }
        
        .bean-1 { top: -40px; left: -40px; width: 220px; transform: rotate(-30deg); opacity: 0.35; }
        .bean-2 { top: 60px; right: -50px; width: 140px; transform: rotate(60deg); opacity: 0.25; }
        .bean-3 { top: 45%; left: -30px; width: 100px; transform: rotate(110deg); opacity: 0.2; }
        .bean-4 { top: 30%; right: 20px; width: 80px; transform: rotate(-45deg); opacity: 0.15; }
        .bean-5 { bottom: 120px; left: 30px; width: 90px; transform: rotate(20deg); opacity: 0.3; }
        .bean-6 { bottom: -30px; right: -30px; width: 190px; transform: rotate(150deg); opacity: 0.35; }
        /* ---------------------------------- */

        h2 { text-align: center; color: #5D4037; font-size: 22px; }
        hr { border: 0; height: 1px; background-color: #D7CCC8; margin-bottom: 20px; }

        .lang-switcher {
            text-align: center;
            margin-bottom: 20px;
            display: flex;
            justify-content: center;
            gap: 10px;
        }
        .lang-switcher a {
            text-decoration: none;
            background-color: #D7CCC8;
            color: #4E342E;
            padding: 6px 18px;
            border-radius: 20px;
            font-size: 14px;
            font-weight: bold;
            transition: 0.3s;
        }
        .lang-switcher a:hover { background-color: #8D6E63; color: white; }
        .lang-switcher a.active { background-color: #6D4C41; color: white; }

        #menu-list {
            display: grid;
            grid-template-columns: repeat(2, 1fr); 
            gap: 12px; 
        }

        .product-card { 
            background: white; 
            padding: 10px; 
            border-radius: 12px; 
            box-shadow: 0 4px 8px rgba(109, 76, 65, 0.08); 
            display: flex; 
            flex-direction: column; 
            align-items: center; 
            text-align: center;
            border: 1px solid #EFEBE9;
            background-color: rgba(255, 255, 255, 0.95); 
        }

        .product-image {
            width: 100%; 
            height: 120px; 
            border-radius: 8px;
            object-fit: cover;
            border: 1px solid #D7CCC8;
            margin-bottom: 10px;
        }

        .product-info {
            width: 100%;
            margin-bottom: 10px;
        }

        .product-name {
            font-size: 15px;
            font-weight: bold;
            display: block;
            margin-bottom: 4px;
            color: #4E342E;
        }

        .price { 
            color: #8D6E63; 
            font-weight: bold; 
            font-size: 13px; 
        }

        .qty-controls {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            width: 100%;
            margin-top: auto; 
        }
        .qty-btn {
            background-color: #EFEBE9;
            color: #5D4037;
            border: none;
            width: 32px;
            height: 32px;
            border-radius: 50%;
            font-size: 18px;
            font-weight: bold;
            cursor: pointer;
            transition: 0.2s;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .qty-btn:hover { background-color: #8D6E63; color: white; }
        .qty-display { font-size: 16px; font-weight: bold; width: 20px; text-align: center; }

        /* Updated Floating Cart Style */
        .floating-cart {
            position: fixed;
            bottom: 0;
            left: 0;
            width: 100%;
            background-color: #6D4C41;
            color: white;
            padding: 15px 20px;
            display: none; /* Changed to block via JavaScript */
            box-shadow: 0 -4px 10px rgba(0,0,0,0.2);
            box-sizing: border-box;
            border-top-left-radius: 20px;
            border-top-right-radius: 20px;
            z-index: 1000;
        }

        /* Order Note Input Style */
        .order-note-input {
            width: 100%;
            padding: 10px;
            border-radius: 8px;
            border: none;
            margin-bottom: 15px;
            font-family: inherit;
            resize: none;
            box-sizing: border-box;
            color: #4E342E;
            background-color: #F7F3EB;
        }
        .order-note-input::placeholder { color: #8D6E63; }

        .submit-btn {
            background-color: white;
            color: #6D4C41;
            border: none;
            padding: 10px 25px;
            border-radius: 8px;
            font-weight: bold;
            font-size: 16px;
            cursor: pointer;
            font-family: inherit;
        }

        .success-msg { 
            background-color: #8D6E63; 
            color: white; 
            padding: 15px; 
            text-align: center; 
            margin-bottom: 20px; 
            border-radius: 8px; 
            font-weight: bold; 
        }
    </style>
</head>
<body>

    <img src="{{ asset('images/bean.png') }}" class="bg-decor bean-1" alt="coffee">
    <img src="{{ asset('images/bean.png') }}" class="bg-decor bean-2" alt="coffee">
    <img src="{{ asset('images/bean.png') }}" class="bg-decor bean-3" alt="coffee">
    <img src="{{ asset('images/bean.png') }}" class="bg-decor bean-4" alt="coffee">
    <img src="{{ asset('images/bean.png') }}" class="bg-decor bean-5" alt="coffee">
    <img src="{{ asset('images/bean.png') }}" class="bg-decor bean-6" alt="coffee">

    <div class="lang-switcher">
        <a href="/lang/ku" class="{{ app()->getLocale() == 'ku' ? 'active' : '' }}">کوردی</a>
        <a href="/lang/ar" class="{{ app()->getLocale() == 'ar' ? 'active' : '' }}">عربي</a>
        <a href="/lang/en" class="{{ app()->getLocale() == 'en' ? 'active' : '' }}">English</a>
    </div>

    <h2>{{ __('welcome') }} ({{ $table->table_number }}) ☕</h2>
    <hr>

    @if(session('success'))
        <div class="success-msg">
            {{ __('success_msg') }}
        </div>
    @endif

    @if(session('error'))
        <div class="success-msg" style="background-color: #B71C1C;">
            {{ __(session('error')) }}
        </div>
    @endif

    <div id="menu-list">
        @foreach($products as $product)
            <div class="product-card">
     <img src="{{ $product->image_url }}" alt="{{ $product->name }}" loading="lazy" class="product-image"> 
                
                <div class="product-info">
                    <span class="product-name">{{ $product->name }}</span>
                    <span class="price">{{ number_format($product->price) }} {{ __('currency') }}</span>
                </div>
                
                <div class="qty-controls">
                    <button type="button" class="qty-btn" onclick="updateCart({{ $product->id }}, -1, {{ $product->price }})">-</button>  
                    <span id="qty-{{ $product->id }}" class="qty-display">0</span>
                    <button type="button" class="qty-btn" onclick="updateCart({{ $product->id }}, 1, {{ $product->price }})">+</button>  
                </div>
            </div>
        @endforeach
    </div>

    @if($products->isEmpty())
        <p style="text-align: center; color: #8D6E63; margin-top: 40px;">{{ __('empty_menu') }}</p>
    @endif

    <div class="floating-cart" id="floating-cart">
        <form id="main-order-form" action="{{ route('order.submit', $table) }}" method="POST" style="margin: 0;">
            @csrf 
            <input type="hidden" name="cart_data" id="cart-data-input">
            
            <textarea name="note" class="order-note-input" rows="2" maxlength="500" placeholder="{{ __('note_placeholder') }}"></textarea>
            
            <div style="display: flex; justify-content: space-between; align-items: center;">
                <div>
                    <span style="font-size: 14px; opacity: 0.9;">{{ __('total') }}:</span><br>
                    <strong id="cart-total" style="font-size: 20px;">0</strong> <strong style="font-size: 14px;">{{ __('currency') }}</strong>
                </div>
                <button type="button" class="submit-btn" id="submit-btn" onclick="submitOrder()">{{ __('order_btn') }}</button>  
            </div>
        </form>
    </div>

    <script>
        // گەڕانەوە بە دوگمەی Back: لاپەڕەکە نوێ بکەرەوە با سەبەتەی کۆن نەمێنێت
        window.addEventListener('pageshow', e => { if (e.persisted) location.reload(); });

        let cart = {};
        let totalAmount = 0;

        function updateCart(productId, change, price) {
            if (!cart[productId]) {
                cart[productId] = { qty: 0, price: price };
            }

            let newQty = cart[productId].qty + change;
            if (newQty < 0) newQty = 0;
            if (newQty > 50) newQty = 50;

            cart[productId].qty = newQty;
            document.getElementById('qty-' + productId).innerText = newQty;

            calculateTotal();
        }

        function calculateTotal() {
            totalAmount = 0;
            let totalItems = 0;

            for (let id in cart) {
                totalAmount += cart[id].qty * cart[id].price;
                totalItems += cart[id].qty;
            }

            document.getElementById('cart-total').innerText = totalAmount.toLocaleString();

            let floatingCart = document.getElementById('floating-cart');
            if (totalItems > 0) {
                floatingCart.style.display = 'block'; // Changed to block
            } else {
                floatingCart.style.display = 'none';
            }
        }

        function submitOrder() {
            if (totalAmount === 0) return;

            let itemsToOrder = [];
            for (let id in cart) {
                if (cart[id].qty > 0) {
                    itemsToOrder.push({ id: Number(id), qty: cart[id].qty });
                }
            }

            document.getElementById('cart-data-input').value = JSON.stringify(itemsToOrder);

            // با دوو جار دەستنان دوو داواکاری نەنێرێت
            document.getElementById('submit-btn').disabled = true;
            document.getElementById('main-order-form').submit();
        }
    </script>
</body>
</html>