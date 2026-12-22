{{-- ڕەنگ و فۆنتی هاوبەش بۆ هەموو لاپەڕەکان --}}
<style>
    @font-face { font-family: Vazirmatn; src: url('{{ asset('fonts/vazirmatn.woff2') }}') format('woff2'); font-weight: 100 900; font-display: swap; }
    :root { --green: #1F3D2E; --green-2: #2F5A43; --cream: #F8F2EA; --card: #FFFDFA; --sand: #EFE5D8; --gold: #C08A3E; --text: #26332B; --muted: #6E746C; }
    * { box-sizing: border-box; }
    body { margin: 0; font-family: Vazirmatn, Tahoma, sans-serif; background: var(--cream); color: var(--text); line-height: 1.6; }
    button, input, textarea { font: inherit; color: inherit; }
    button { cursor: pointer; border: 0; }
    :focus-visible { outline: 3px solid var(--gold); outline-offset: 2px; }
</style>
