```html
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mô Phỏng Thí Nghiệm Định Luật Charles</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Inter', sans-serif;
            background-color: #f8fafc;
            color: #0f172a;
        }
        /* Thanh trượt điều chỉnh nhiệt độ */
        input[type=range] {
            -webkit-appearance: none;
            appearance: none;
            background: transparent;
        }
        input[type=range]::-webkit-slider-runnable-track {
            height: 10px;
            border-radius: 999px;
            background: linear-gradient(90deg, #0284c7 0%, #38bdf8 15%, #10b981 35%, #f59e0b 70%, #ef4444 100%);
        }
        input[type=range]::-webkit-slider-thumb {
            -webkit-appearance: none;
            appearance: none;
            height: 24px;
            width: 24px;
            border-radius: 50%;
            background: #ffffff;
            border: 3px solid #1d4ed8;
            box-shadow: 0 2px 6px rgba(15, 23, 42, 0.28);
            margin-top: -7px;
            cursor: pointer;
            transition: transform 0.15s ease, border-color 0.15s ease;
        }
        input[type=range]::-webkit-slider-thumb:hover {
            transform: scale(1.14);
            border-color: #ea580c;
        }
        canvas {
            display: block;
            width: 100%;
            height: 100%;
        }
    </style>
</head>
<body class="min-h-screen flex flex-col justify-between">

    <!-- HEADER: Gọn gàng, chuẩn khoa học -->
    <header class="bg-gradient-to-r from-slate-900 via-blue-950 to-indigo-950 text-white shadow-md border-b border-slate-800">
        <div class="max-w-7xl mx-auto px-4 py-5 sm:px-6 lg:px-8 text-center">
            <h1 class="text-xl sm:text-3xl font-extrabold tracking-tight">
                MÔ PHỎNG THÍ NGHIỆM ĐỊNH LUẬT CHARLES
            </h1>
            <p class="text-sky-200 text-sm sm:text-base mt-1.5 font-medium">
                Khảo sát quá trình đẳng áp của một lượng khí xác định (p = const)
            </p>
        </div>
    </header>

    <!-- MAIN CONTENT: Bố cục 1 trang liền mạch -->
    <main class="max-w-7xl w-full mx-auto px-4 py-6 sm:px-6 lg:px-8 space-y-6 flex-grow">

        <!-- Thông báo trạng thái nhỏ (thay thế alert) -->
        <div id="toastBox" class="fixed bottom-5 right-5 z-50 transform translate-y-24 opacity-0 transition-all duration-300 pointer-events-none">
            <div class="bg-slate-900 text-white px-4 py-3 rounded-xl shadow-2xl border border-slate-700 flex items-center gap-2.5 text-xs sm:text-sm font-medium">
                <span class="w-2.5 h-2.5 rounded-full bg-emerald-400"></span>
                <span id="toastText">Thông báo</span>
            </div>
        </div>

        <!-- PHẦN 1: KHU VỰC THÍ NGHIỆM TƯƠNG TÁC & BẢNG XỬ LÝ SỐ LIỆU -->
        <section class="grid grid-cols-1 lg:grid-cols-12 gap-6">
            
            <!-- CỘT TRÁI (7 CỘT): MÔ HÌNH THÍ NGHIỆM TRỰC QUAN -->
            <div class="lg:col-span-7 flex flex-col">
                <div class="bg-white rounded-2xl shadow-sm border border-slate-200 overflow-hidden flex flex-col h-full">
                    
                    <!-- Tiêu đề bộ dụng cụ -->
                    <div class="bg-slate-50 border-b border-slate-200 px-4 py-3 flex flex-wrap items-center justify-between gap-2">
                        <div class="flex items-center gap-2">
                            <span class="w-3 h-3 rounded-full bg-blue-600"></span>
                            <h2 class="font-bold text-slate-800 text-sm sm:text-base">
                                Bộ Thí Nghiệm Bình Khí - Bể Điều Nhiệt - Ống Chia Vạch
                            </h2>
                        </div>
                        <span class="text-xs font-bold px-2.5 py-1 rounded-lg bg-emerald-100 text-emerald-800 border border-emerald-200">
                            Đẳng áp: p = 1.00 atm
                        </span>
                    </div>

                    <!-- 5 Chỉ số đo thời gian thực -->
                    <div class="grid grid-cols-2 sm:grid-cols-5 gap-2 p-3 bg-slate-100/80 border-b border-slate-200">
                        <div class="bg-white p-2 rounded-xl border border-slate-200 text-center">
                            <div class="text-[10px] font-bold text-slate-500 uppercase">Nhiệt độ (t)</div>
                            <div id="readCelsius" class="text-sm sm:text-base font-extrabold text-orange-600 mt-0.5">25 °C</div>
                        </div>
                        <div class="bg-white p-2 rounded-xl border border-slate-200 text-center">
                            <div class="text-[10px] font-bold text-slate-500 uppercase">Nhiệt độ (T)</div>
                            <div id="readKelvin" class="text-sm sm:text-base font-extrabold text-rose-600 mt-0.5">298 K</div>
                        </div>
                        <div class="bg-white p-2 rounded-xl border border-slate-200 text-center">
                            <div class="text-[10px] font-bold text-slate-500 uppercase">Thể tích (V)</div>
                            <div id="readVolume" class="text-sm sm:text-base font-extrabold text-blue-700 mt-0.5">298.0 ml</div>
                        </div>
                        <div class="bg-white p-2 rounded-xl border border-slate-200 text-center">
                            <div class="text-[10px] font-bold text-slate-500 uppercase">Áp suất (p)</div>
                            <div class="text-sm sm:text-base font-extrabold text-emerald-700 mt-0.5">1.00 atm</div>
                        </div>
                        <div class="col-span-2 sm:col-span-1 bg-blue-50/80 p-2 rounded-xl border border-blue-200 text-center">
                            <div class="text-[10px] font-bold text-blue-800 uppercase">Tỉ số V / T</div>
                            <div id="readRatio" class="text-sm sm:text-base font-extrabold text-indigo-800 mt-0.5">1.00 ml/K</div>
                        </div>
                    </div>

                    <!-- Khung Canvas mô phỏng 60fps -->
                    <div id="canvasWrapper" class="relative w-full h-[420px] sm:h-[460px] bg-gradient-to-b from-slate-50 to-slate-200/70 select-none flex-grow">
                        <canvas id="simCanvas"></canvas>
                    </div>

                    <!-- Chú thích diễn biến vật lý trực tiếp -->
                    <div class="bg-blue-50/90 border-t border-blue-100 px-4 py-3 text-xs sm:text-sm text-slate-700 flex items-start gap-2.5">
                        <span class="text-blue-700 font-extrabold text-base leading-none mt-0.5">ℹ</span>
                        <p id="physicsStatusText">
                            Ở nhiệt độ phòng <strong>25°C (298 K)</strong>, giọt thủy ngân nằm cân bằng tại vạch <strong>298.0 ml</strong>. Áp suất khối khí bên trong bình cầu cân bằng với áp suất khí quyển bên ngoài (<strong>1.00 atm</strong>).
                        </p>
                    </div>
                </div>
            </div>

            <!-- CỘT PHẢI (5 CỘT): ĐIỀU KHIỂN NHIỆT ĐỘ & BẢNG XỬ LÝ SỐ LIỆU -->
            <div class="lg:col-span-5 flex flex-col gap-5">
                
                <!-- Bảng điều khiển nhiệt độ -->
                <div class="bg-white rounded-2xl shadow-sm border border-slate-200 p-4 sm:p-5">
                    <div class="flex items-center justify-between mb-3">
                        <h3 class="font-bold text-slate-800 text-sm sm:text-base flex items-center gap-2">
                            <span class="w-2.5 h-2.5 rounded-full bg-orange-500"></span>
                            Điều Khiển Nhiệt Độ Bể Điều Nhiệt
                        </h3>
                        <span id="badgeCurrentTemp" class="px-2.5 py-1 rounded-lg bg-orange-100 text-orange-800 font-extrabold text-xs">
                            25°C • 298 K
                        </span>
                    </div>

                    <!-- Thanh trượt từ -10°C đến 100°C -->
                    <div class="mb-4">
                        <div class="flex justify-between text-[11px] font-bold text-slate-500 mb-1.5">
                            <span>-10°C (263 K)</span>
                            <span>45°C (318 K)</span>
                            <span>100°C (373 K)</span>
                        </div>
                        <input id="tempSlider" type="range" min="-10" max="100" step="1" value="25" class="w-full">
                    </div>

                    <!-- Các nút mốc nhiệt độ nhanh -->
                    <div class="mb-4">
                        <div class="text-xs font-bold text-slate-500 uppercase mb-2">Chọn nhanh trạng thái nhiệt độ:</div>
                        <div class="grid grid-cols-2 sm:grid-cols-4 gap-2">
                            <button onclick="setTemperature(0)" class="py-2 px-2 rounded-xl border border-sky-200 bg-sky-50 hover:bg-sky-100 text-sky-900 font-bold text-xs transition text-center">
                                ❄️ Nước đá<br><span class="text-[11px] font-semibold text-sky-700">0°C (273 K)</span>
                            </button>
                            <button onclick="setTemperature(25)" class="py-2 px-2 rounded-xl border border-emerald-200 bg-emerald-50 hover:bg-emerald-100 text-emerald-900 font-bold text-xs transition text-center">
                                🌡️ Nhiệt độ phòng<br><span class="text-[11px] font-semibold text-emerald-700">25°C (298 K)</span>
                            </button>
                            <button onclick="setTemperature(50)" class="py-2 px-2 rounded-xl border border-amber-200 bg-amber-50 hover:bg-amber-100 text-amber-900 font-bold text-xs transition text-center">
                                ♨️ Nước ấm<br><span class="text-[11px] font-semibold text-amber-700">50°C (323 K)</span>
                            </button>
                            <button onclick="setTemperature(90)" class="py-2 px-2 rounded-xl border border-rose-200 bg-rose-50 hover:bg-rose-100 text-rose-900 font-bold text-xs transition text-center">
                                🔥 Nước sôi<br><span class="text-[11px] font-semibold text-rose-700">90°C (363 K)</span>
                            </button>
                        </div>
                    </div>

                    <!-- Nút hành động -->
                    <div class="flex gap-2.5">
                        <button onclick="recordMeasurement()" class="flex-1 bg-blue-700 hover:bg-blue-800 active:scale-[0.99] text-white font-bold py-3 px-4 rounded-xl shadow-sm transition flex items-center justify-center gap-2 text-xs sm:text-sm">
                            <span>📝 Ghi số liệu</span>
                        </button>
                        <button onclick="clearMeasurements()" class="bg-rose-50 hover:bg-rose-100 text-rose-700 border border-rose-200 font-bold py-3 px-4 rounded-xl transition text-xs sm:text-sm">
                            🗑️ Xóa bảng
                        </button>
                    </div>
                </div>

                <!-- Bảng xử lý số liệu thực nghiệm -->
                <div class="bg-white rounded-2xl shadow-sm border border-slate-200 p-4 sm:p-5 flex-grow flex flex-col">
                    <div class="flex items-center justify-between mb-2.5">
                        <h3 class="font-bold text-slate-800 text-sm sm:text-base flex items-center gap-2">
                            <span class="w-2.5 h-2.5 rounded-full bg-emerald-600"></span>
                            Bảng Xử Lý Số Liệu Thực Nghiệm
                        </h3>
                        <span class="text-[11px] font-semibold text-slate-600 bg-slate-100 px-2.5 py-0.5 rounded-md">
                            p = 1.00 atm
                        </span>
                    </div>

                    <div class="overflow-x-auto rounded-xl border border-slate-200">
                        <table class="w-full text-center border-collapse text-xs">
                            <thead>
                                <tr class="bg-slate-100 text-slate-700 border-b border-slate-200 font-bold">
                                    <th class="py-2.5 px-1.5">Lần đo</th>
                                    <th class="py-2.5 px-1.5">t (°C)</th>
                                    <th class="py-2.5 px-1.5">T (K)</th>
                                    <th class="py-2.5 px-1.5">V (ml)</th>
                                    <th class="py-2.5 px-1.5 text-blue-700">V / T (ml/K)</th>
                                    <th class="py-2.5 px-1.5 text-slate-600">Sai số (%)</th>
                                </tr>
                            </thead>
                            <tbody id="dataTableBody" class="divide-y divide-slate-100 font-medium text-slate-800">
                                <!-- Dữ liệu render bằng JS -->
                            </tbody>
                        </table>
                    </div>

                    <!-- Giá trị trung bình & Kết luận thực nghiệm -->
                    <div class="mt-3.5 bg-gradient-to-br from-emerald-50 to-teal-50 border border-emerald-200 rounded-xl p-3.5 space-y-2">
                        <div class="flex flex-wrap items-center justify-between gap-2 text-xs font-bold text-emerald-950 border-b border-emerald-200/80 pb-2">
                            <span>Giá trị trung bình (V/T)<sub>tb</sub>:</span>
                            <span id="meanRatioDisplay" class="px-2 py-0.5 rounded bg-white text-emerald-800 border border-emerald-300 font-extrabold">
                                1.000 ml/K
                            </span>
                        </div>
                        <p id="conclusionSummary" class="text-xs sm:text-[13px] text-slate-700 leading-relaxed">
                            Hãy chọn thêm các mốc nhiệt độ khác và bấm <strong>"Ghi số liệu"</strong> để kiểm chứng tỉ số <strong class="text-blue-800">V / T = hằng số</strong> trong quá trình đẳng áp.
                        </p>
                    </div>
                </div>
            </div>
        </section>

        <!-- PHẦN 2: CƠ SỞ LÝ THUYẾT & ỨNG DỤNG THỰC TẾ (2 CỘT LIỀN MẠCH BÊN DƯỚI) -->
        <section class="grid grid-cols-1 lg:grid-cols-12 gap-6">
            
            <!-- CARD 1: CƠ SỞ LÝ THUYẾT & GIẢI THÍCH VI MÔ (5 CỘT) -->
            <div class="lg:col-span-5 bg-white rounded-2xl shadow-sm border border-slate-200 p-5 sm:p-6 flex flex-col justify-between">
                <div>
                    <div class="flex items-center gap-2.5 mb-3">
                        <span class="w-8 h-8 rounded-xl bg-blue-100 text-blue-700 flex items-center justify-center font-extrabold text-base">📘</span>
                        <h2 class="text-base sm:text-lg font-extrabold text-slate-900">
                            Cơ Sở Lý Thuyết & Giải Thích Vi Mô
                        </h2>
                    </div>

                    <div class="space-y-3.5 text-xs sm:text-sm text-slate-700 leading-relaxed">
                        <div class="bg-slate-50 rounded-xl p-3.5 border border-slate-200">
                            <p class="font-bold text-slate-900 mb-1">1. Phát biểu Định luật Charles:</p>
                            <p>
                                Trong quá trình biến đổi trạng thái của một lượng khí xác định khi giữ <strong>áp suất không đổi (quá trình đẳng áp)</strong>, thể tích của khối khí tỉ lệ thuận với nhiệt độ tuyệt đối của nó.
                            </p>
                            <div class="mt-2.5 bg-white border border-blue-200 rounded-lg py-2 px-3 text-center font-extrabold text-blue-800 text-sm sm:text-base">
                                V / T = hằng số &nbsp;&nbsp;⇔&nbsp;&nbsp; V₁ / T₁ = V₂ / T₂
                            </div>
                            <p class="text-[11px] text-slate-500 mt-1.5 text-center">
                                Trong đó: <strong class="text-slate-700">T (K) = t (°C) + 273</strong> là nhiệt độ tuyệt đối.
                            </p>
                        </div>

                        <div class="bg-indigo-50/60 rounded-xl p-3.5 border border-indigo-100">
                            <p class="font-bold text-indigo-950 mb-1">2. Giải thích vi mô bằng Thuyết động học phân tử:</p>
                            <p>
                                Khi tăng nhiệt độ tuyệt đối <strong class="text-slate-900">T</strong>, các phân tử khí chuyển động nhiệt hỗn loạn nhanh hơn và va chạm mạnh hơn vào giọt thủy ngân. Lực đẩy tăng làm giọt thủy ngân dịch chuyển ra ngoài, giúp <strong>thể tích V tăng lên</strong> và mật độ phân tử khí giảm xuống cho tới khi áp suất bên trong bình cân bằng lại với áp suất khí quyển bên ngoài (<strong class="text-slate-900">p = 1.00 atm</strong>).
                            </p>
                        </div>
                    </div>
                </div>
            </div>

            <!-- CARD 2: ỨNG DỤNG & GIẢI PHÁP THỰC TẾ (7 CỘT) -->
            <div class="lg:col-span-7 bg-white rounded-2xl shadow-sm border border-slate-200 p-5 sm:p-6">
                <div class="flex items-center gap-2.5 mb-4">
                    <span class="w-8 h-8 rounded-xl bg-emerald-100 text-emerald-700 flex items-center justify-center font-extrabold text-base">💡</span>
                    <div>
                        <h2 class="text-base sm:text-lg font-extrabold text-slate-900">
                            Ứng Dụng & Giải Pháp Thực Tế Của Quá Trình Đẳng Áp
                        </h2>
                    </div>
                </div>

                <div class="grid grid-cols-1 sm:grid-cols-2 gap-3.5">
                    <!-- Ứng dụng 1 -->
                    <div class="rounded-xl border border-orange-200 bg-orange-50/50 p-3.5">
                        <div class="flex items-center gap-2 font-extrabold text-slate-900 text-xs sm:text-sm mb-1.5">
                            <span class="text-lg">🎈</span>
                            <span>1. Nguyên lý bay của Khinh khí cầu</span>
                        </div>
                        <p class="text-xs text-slate-700 leading-relaxed">
                            Đốt nóng không khí bên trong khoang khí cầu (miệng dưới thông với khí quyển nên quá trình là đẳng áp) làm nhiệt độ <strong>T</strong> tăng, thể tích khối khí nở ra và tràn bớt ra ngoài. Khối lượng riêng không khí nóng nhỏ hơn không khí lạnh xung quanh tạo lực đẩy Archimedes nâng khí cầu bay lên.
                        </p>
                    </div>

                    <!-- Ứng dụng 2 -->
                    <div class="rounded-xl border border-sky-200 bg-sky-50/50 p-3.5">
                        <div class="flex items-center gap-2 font-extrabold text-slate-900 text-xs sm:text-sm mb-1.5">
                            <span class="text-lg">🏓</span>
                            <span>2. Phục hồi quả bóng bàn bị bẹp</span>
                        </div>
                        <p class="text-xs text-slate-700 leading-relaxed">
                            Khi ngâm quả bóng bàn bị móp (không thủng) vào nước nóng, lượng khí bên trong nhận nhiệt làm nhiệt độ <strong>T</strong> tăng lên. Khí giãn nở làm tăng thể tích <strong>V</strong>, tạo lực đẩy phần vỏ nhựa bị lõm phồng tròn trở lại hình dạng ban đầu.
                        </p>
                    </div>

                    <!-- Ứng dụng 3 -->
                    <div class="rounded-xl border border-rose-200 bg-rose-50/50 p-3.5">
                        <div class="flex items-center gap-2 font-extrabold text-slate-900 text-xs sm:text-sm mb-1.5">
                            <span class="text-lg">⚠️</span>
                            <span>3. An toàn lốp xe & bình gas mùa nắng</span>
                        </div>
                        <p class="text-xs text-slate-700 leading-relaxed">
                            Dưới trời nắng nóng, nhiệt độ <strong>T</strong> tăng khiến khí trong lốp xe và bình chứa giãn nở mạnh. Giải pháp an toàn là không bơm lốp xe quá căng vào mùa hè và tuyệt đối không đặt bình gas mini, bình xịt khí nén gần nguồn nhiệt để tránh nguy cơ nổ.
                        </p>
                    </div>

                    <!-- Ứng dụng 4 -->
                    <div class="rounded-xl border border-emerald-200 bg-emerald-50/50 p-3.5">
                        <div class="flex items-center gap-2 font-extrabold text-slate-900 text-xs sm:text-sm mb-1.5">
                            <span class="text-lg">🌉</span>
                            <span>4. Thiết kế khe co giãn nhiệt kỹ thuật</span>
                        </div>
                        <p class="text-xs text-slate-700 leading-relaxed">
                            Trong các đường ống dẫn khí công nghiệp, bình giãn nở hệ thống nước nóng và khe co giãn cầu đường, kỹ sư luôn tính toán khoảng trống dự phòng để khi nhiệt độ môi trường tăng cao, môi chất và vật liệu giãn nở tự do mà không làm nứt vỡ kết cấu.
                        </p>
                    </div>
                </div>
            </div>

        </section>

    </main>

    <!-- FOOTER -->
    <footer class="bg-white border-t border-slate-200 py-3 px-4 text-center text-xs text-slate-500">
        Mô phỏng trực quan Định luật Charles • Quá trình biến đổi trạng thái đẳng áp của khí lý tưởng.
    </footer>

    <script>
        /**
         * MÔ PHỎNG THÍ NGHIỆM ĐỊNH LUẬT CHARLES (QUÁ TRÌNH ĐẲNG ÁP)
         * Quy ước vật lý trong mô phỏng:
         * - Áp suất đẳng áp: p = 1.00 atm = const
         * - Nhiệt độ khảo sát: t từ -10°C (T = 263 K) đến 100°C (T = 373 K)
         * - Thể tích khí chuẩn: V(ml) = T(K) * 1.00 (ml/K)
         * - Có mô phỏng độ dao động thực nghiệm nhỏ (±0.2 ml) khi ghi số liệu để bảng tính sai số thực tế và trực quan.
         */

        const canvas = document.getElementById('simCanvas');
        const ctx = canvas.getContext('2d');
        const canvasWrapper = document.getElementById('canvasWrapper');
        const tempSlider = document.getElementById('tempSlider');

        const readCelsius = document.getElementById('readCelsius');
        const readKelvin = document.getElementById('readKelvin');
        const readVolume = document.getElementById('readVolume');
        const readRatio = document.getElementById('readRatio');
        const badgeCurrentTemp = document.getElementById('badgeCurrentTemp');
        const physicsStatusText = document.getElementById('physicsStatusText');
        const dataTableBody = document.getElementById('dataTableBody');
        const meanRatioDisplay = document.getElementById('meanRatioDisplay');
        const conclusionSummary = document.getElementById('conclusionSummary');

        // Biến trạng thái
        let targetTempC = 25;
        let currentTempC = 25;
        let records = [];
        let molecules = [];
        const NUM_MOLECULES = 44;

        // Khởi tạo các phân tử khí bên trong bình cầu
        function initMolecules() {
            molecules = [];
            for (let i = 0; i < NUM_MOLECULES; i++) {
                const r = Math.sqrt(Math.random()) * 0.8;
                const theta = Math.random() * Math.PI * 2;
                const dir = Math.random() * Math.PI * 2;
                molecules.push({
                    nx: Math.cos(theta) * r,
                    ny: Math.sin(theta) * r,
                    vx: Math.cos(dir),
                    vy: Math.sin(dir),
                    radius: 3.4 + Math.random() * 1.4
                });
            }
        }

        // Điều chỉnh độ phân giải Canvas sắc nét
        function resizeCanvas() {
            const rect = canvasWrapper.getBoundingClientRect();
            const dpr = window.devicePixelRatio || 1;
            canvas.width = rect.width * dpr;
            canvas.height = rect.height * dpr;
            ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
        }

        // Thông báo toast nhỏ
        let toastTimeout;
        function showToast(msg) {
            const box = document.getElementById('toastBox');
            const txt = document.getElementById('toastText');
            txt.textContent = msg;
            box.classList.remove('translate-y-24', 'opacity-0');
            clearTimeout(toastTimeout);
            toastTimeout = setTimeout(() => {
                box.classList.add('translate-y-24', 'opacity-0');
            }, 2200);
        }

        // Cập nhật chỉ số hiển thị và chú thích hiện tượng
        function updateReadouts(celsius) {
            const t = Math.round(celsius);
            const T = t + 273;
            const V = T.toFixed(1);
            const ratio = (T / T).toFixed(2);

            readCelsius.textContent = `${t} °C`;
            readKelvin.textContent = `${T} K`;
            readVolume.textContent = `${V} ml`;
            readRatio.textContent = `${ratio} ml/K`;
            badgeCurrentTemp.textContent = `${t}°C • ${T} K`;

            if (t <= 5) {
                physicsStatusText.innerHTML = `Khi làm lạnh bể nước xuống <strong>${t}°C (${T} K)</strong>, phân tử khí chuyển động chậm lại. Áp suất khí quyển bên ngoài (<strong>1.00 atm</strong>) đẩy giọt thủy ngân dịch chuyển sang trái về vạch <strong>${V} ml</strong> để duy trì trạng thái đẳng áp.`;
            } else if (t <= 35) {
                physicsStatusText.innerHTML = `Ở nhiệt độ phòng <strong>${t}°C (${T} K)</strong>, giọt thủy ngân nằm cân bằng tại vạch <strong>${V} ml</strong>. Áp suất khối khí bên trong bình cầu cân bằng với áp suất khí quyển bên ngoài (<strong>1.00 atm</strong>).`;
            } else if (t <= 70) {
                physicsStatusText.innerHTML = `Khi tăng nhiệt độ bể lên <strong>${t}°C (${T} K)</strong>, các phân tử khí chuyển động nhiệt nhanh hơn, va chạm mạnh đẩy giọt thủy ngân dịch sang phải tới vạch <strong>${V} ml</strong> để giữ áp suất không đổi ở <strong>1.00 atm</strong>.`;
            } else {
                physicsStatusText.innerHTML = `Ở nhiệt độ cao <strong>${t}°C (${T} K)</strong>, động năng trung bình của phân tử khí tăng mạnh, khối khí giãn nở đẩy giọt thủy ngân tới vạch <strong>${V} ml</strong> (tỉ số <strong>V / T = 1.00 ml/K</strong>).`;
            }
        }

        // Đặt nhiệt độ từ nút bấm nhanh
        function setTemperature(val) {
            targetTempC = val;
            tempSlider.value = val;
            updateReadouts(val);
        }

        // Lắng nghe thanh trượt
        tempSlider.addEventListener('input', (e) => {
            targetTempC = parseFloat(e.target.value);
            updateReadouts(targetTempC);
        });

        // Ghi số liệu vào bảng xử lý
        function recordMeasurement() {
            const t = Math.round(targetTempC);
            const T = t + 273;

            if (records.some(item => item.t === t)) {
                showToast(`Mốc nhiệt độ t = ${t}°C đã có trong bảng!`);
                return;
            }

            // Thêm dao động đọc vạch chia nhỏ tự nhiên (±0.1 hoặc 0.0 ml) để mô phỏng phép đo thực nghiệm
            const jitter = records.length === 0 ? 0 : (Math.random() > 0.5 ? 0.1 : -0.1);
            const V = Number((T + jitter).toFixed(1));
            const ratio = V / T;

            records.push({ t, T, V, ratio });
            renderDataTable();
            showToast(`Đã ghi: t = ${t}°C | T = ${T} K | V = ${V.toFixed(1)} ml`);
        }

        // Xóa bảng số liệu
        function clearMeasurements() {
            records = [];
            renderDataTable();
            showToast('Đã xóa bảng số liệu.');
        }

        // Vẽ lại bảng xử lý số liệu và tính trung bình, sai số tương đối
        function renderDataTable() {
            dataTableBody.innerHTML = '';

            if (records.length === 0) {
                dataTableBody.innerHTML = `
                    <tr>
                        <td colspan="6" class="py-6 px-3 text-center text-slate-400 text-xs">
                            Chưa có dữ liệu. Hãy điều chỉnh nhiệt độ và bấm <strong>"Ghi số liệu"</strong>.
                        </td>
                    </tr>
                `;
                meanRatioDisplay.textContent = '--- ml/K';
                conclusionSummary.innerHTML = `Hãy chọn các mốc nhiệt độ khác nhau và bấm <strong>"Ghi số liệu"</strong> để hệ thống tính toán tỉ số trung bình và sai số tương đối.`;
                return;
            }

            // Tính giá trị trung bình của tỉ số V/T
            const sumRatio = records.reduce((acc, item) => acc + item.ratio, 0);
            const meanRatio = sumRatio / records.length;
            meanRatioDisplay.textContent = `${meanRatio.toFixed(3)} ml/K`;

            records.forEach((row, idx) => {
                const relError = (Math.abs(row.ratio - meanRatio) / meanRatio) * 100;
                const tr = document.createElement('tr');
                tr.className = idx % 2 === 0 ? 'bg-white' : 'bg-slate-50/80';
                tr.innerHTML = `
                    <td class="py-2 px-1.5 font-bold text-slate-500">${idx + 1}</td>
                    <td class="py-2 px-1.5 font-bold text-orange-600">${row.t}</td>
                    <td class="py-2 px-1.5 font-bold text-rose-600">${row.T}</td>
                    <td class="py-2 px-1.5 font-extrabold text-blue-700">${row.V.toFixed(1)}</td>
                    <td class="py-2 px-1.5 font-extrabold text-emerald-700 bg-emerald-50/50">${row.ratio.toFixed(3)}</td>
                    <td class="py-2 px-1.5 font-semibold text-slate-600">${relError.toFixed(2)}%</td>
                `;
                dataTableBody.appendChild(tr);
            });

            if (records.length === 1) {
                conclusionSummary.innerHTML = `Đã ghi <strong>1 lần đo</strong> tại t = ${records[0].t}°C (T = ${records[0].T} K). Hãy đo thêm ít nhất 1–2 mốc nhiệt độ khác để kiểm chứng tính không đổi của tỉ số V/T.`;
            } else {
                const minT = Math.min(...records.map(r => r.T));
                const maxT = Math.max(...records.map(r => r.T));
                conclusionSummary.innerHTML = `Qua <strong>${records.length} lần đo</strong> (từ <strong>${minT} K</strong> đến <strong>${maxT} K</strong>) ở áp suất không đổi <strong>p = 1.00 atm</strong>: tỉ số <strong>V / T ≈ ${meanRatio.toFixed(3)} ml/K</strong> gần như không đổi (sai số &lt; 0.1%), chứng tỏ thể tích tỉ lệ thuận với nhiệt độ tuyệt đối.`;
            }
        }

        /**
         * VẼ MÔ HÌNH THÍ NGHIỆM TRÊN CANVAS (60 FPS)
         */
        function drawSimulation(timestamp) {
            const w = canvasWrapper.clientWidth;
            const h = canvasWrapper.clientHeight;
            ctx.clearRect(0, 0, w, h);

            // Nội suy nhiệt độ mượt mà
            currentTempC += (targetTempC - currentTempC) * 0.14;
            const currentKelvin = currentTempC + 273;
            const currentVolume = currentKelvin; // ml (từ 263 ml đến 373 ml)

            // Kích thước bể điều nhiệt và bình cầu thủy tinh
            const bathW = Math.min(215, w * 0.38);
            const bathH = Math.min(235, h * 0.56);
            const bathX = Math.max(22, w * 0.06);
            const bathY = h - bathH - 52;

            const flaskRadius = Math.min(bathW * 0.34, bathH * 0.34);
            const flaskCX = bathX + bathW * 0.5;
            const flaskCY = bathY + bathH * 0.58;

            // 1. Vẽ bể điều nhiệt (nước đổi màu, viên đá lạnh hoặc cuộn dây gia nhiệt)
            drawWaterBath(bathX, bathY, bathW, bathH, currentTempC, timestamp);

            // 2. Vẽ ống mao dẫn chia độ nằm ngang & cổ bình cầu
            const neckW = 22;
            const tubeTopY = bathY - 26;
            const tubeCenterY = tubeTopY + 11;
            const tubeStartX = flaskCX + neckW / 2;
            const tubeEndX = w - Math.max(22, w * 0.05);
            const tubeW = tubeEndX - tubeStartX;
            const tubeH = 22;

            // Thân ống thủy tinh ngang
            ctx.fillStyle = 'rgba(255, 255, 255, 0.9)';
            ctx.fillRect(tubeStartX, tubeTopY, tubeW, tubeH);
            ctx.strokeStyle = '#334155';
            ctx.lineWidth = 2.4;
            ctx.strokeRect(tubeStartX, tubeTopY, tubeW, tubeH);

            // Cổ bình nối thẳng lên ống ngang
            ctx.fillStyle = 'rgba(255, 255, 255, 0.92)';
            ctx.fillRect(flaskCX - neckW / 2, tubeTopY, neckW, flaskCY - flaskRadius - tubeTopY + 6);
            ctx.strokeStyle = '#334155';
            ctx.lineWidth = 2.4;
            ctx.beginPath();
            ctx.moveTo(flaskCX - neckW / 2, flaskCY - flaskRadius + 4);
            ctx.lineTo(flaskCX - neckW / 2, tubeTopY);
            ctx.lineTo(tubeStartX, tubeTopY);
            ctx.moveTo(flaskCX + neckW / 2, flaskCY - flaskRadius + 4);
            ctx.lineTo(flaskCX + neckW / 2, tubeTopY + tubeH);
            ctx.stroke();

            // 3. Vị trí giọt thủy ngân chỉ thị trên thang chia độ (từ 250 ml đến 390 ml)
            const minScaleV = 250;
            const maxScaleV = 390;
            const padLeft = 20;
            const padRight = 36;
            const usableLen = Math.max(120, tubeW - padLeft - padRight);

            const vRatio = (currentVolume - minScaleV) / (maxScaleV - minScaleV);
            const mercuryX = tubeStartX + padLeft + vRatio * usableLen;
            const mercuryW = 16;

            // Tô màu khối khí bên trong cổ bình và phần ống bên trái giọt thủy ngân
            const tint = getGasTint(currentTempC, 0.25);
            ctx.fillStyle = tint;
            ctx.fillRect(flaskCX - neckW / 2 + 2, tubeTopY + 2, neckW - 4, flaskCY - flaskRadius - tubeTopY + 4);
            ctx.fillRect(tubeStartX, tubeTopY + 2, Math.max(0, mercuryX - tubeStartX), tubeH - 4);

            // Vạch chia thể tích trên ống mao dẫn
            drawTubeScale(tubeStartX + padLeft, usableLen, tubeTopY, minScaleV, maxScaleV);

            // Giọt thủy ngân chỉ thị
            const mercGrad = ctx.createLinearGradient(mercuryX, tubeTopY, mercuryX + mercuryW, tubeTopY + tubeH);
            mercGrad.addColorStop(0, '#475569');
            mercGrad.addColorStop(0.5, '#e2e8f0');
            mercGrad.addColorStop(1, '#1e293b');
            ctx.fillStyle = mercGrad;
            roundRect(ctx, mercuryX, tubeTopY + 2, mercuryW, tubeH - 4, 5);
            ctx.fill();
            ctx.strokeStyle = '#dc2626';
            ctx.lineWidth = 2;
            ctx.stroke();

            // Vạch đỏ gióng xuống & nhãn giá trị V hiện tại
            ctx.strokeStyle = '#dc2626';
            ctx.lineWidth = 1.8;
            ctx.setLineDash([4, 3]);
            ctx.beginPath();
            ctx.moveTo(mercuryX, tubeTopY + tubeH);
            ctx.lineTo(mercuryX, tubeTopY + tubeH + 44);
            ctx.stroke();
            ctx.setLineDash([]);

            const vText = `V = ${currentVolume.toFixed(1)} ml`;
            ctx.font = '800 12px Inter, sans-serif';
            const badgeW = ctx.measureText(vText).width + 16;
            const badgeX = Math.min(w - badgeW - 10, Math.max(tubeStartX, mercuryX - badgeW / 2));
            const badgeY = tubeTopY + tubeH + 44;

            ctx.fillStyle = '#dc2626';
            roundRect(ctx, badgeX, badgeY, badgeW, 25, 7);
            ctx.fill();
            ctx.fillStyle = '#ffffff';
            ctx.textAlign = 'center';
            ctx.textBaseline = 'middle';
            ctx.fillText(vText, badgeX + badgeW / 2, badgeY + 12.5);

            // Mũi tên áp suất khí quyển p0 = 1.00 atm từ đầu hở bên phải
            drawAtmospherePressure(mercuryX + mercuryW, tubeEndX, tubeCenterY);

            // 4. Vẽ bình cầu thủy tinh & chuyển động nhiệt của các phân tử khí
            ctx.save();
            ctx.beginPath();
            ctx.arc(flaskCX, flaskCY, flaskRadius, 0, Math.PI * 2);
            ctx.fillStyle = '#ffffff';
            ctx.fill();
            ctx.fillStyle = getGasTint(currentTempC, 0.36);
            ctx.fill();
            ctx.clip();

            // Tốc độ chuyển động nhiệt tỉ lệ với căn bậc hai của T
            const speed = Math.sqrt(currentKelvin / 298) * 0.018;
            molecules.forEach(m => {
                m.nx += m.vx * speed;
                m.ny += m.vy * speed;

                const dist = Math.hypot(m.nx, m.ny);
                if (dist >= 0.84) {
                    const ux = m.nx / dist;
                    const uy = m.ny / dist;
                    const dot = m.vx * ux + m.vy * uy;
                    m.vx -= 2 * dot * ux;
                    m.vy -= 2 * dot * uy;
                    m.nx = ux * 0.83;
                    m.ny = uy * 0.83;
                }

                const mx = flaskCX + m.nx * flaskRadius;
                const my = flaskCY + m.ny * flaskRadius;

                ctx.beginPath();
                ctx.arc(mx, my, m.radius, 0, Math.PI * 2);
                ctx.fillStyle = currentTempC <= 5 ? '#0284c7' : (currentTempC <= 55 ? '#1d4ed8' : '#ea580c');
                ctx.fill();
            });
            ctx.restore();

            // Viền bình cầu thủy tinh
            ctx.beginPath();
            ctx.arc(flaskCX, flaskCY, flaskRadius, 0, Math.PI * 2);
            ctx.strokeStyle = '#1e293b';
            ctx.lineWidth = 3;
            ctx.stroke();

            // Nhãn bên trong bình cầu
            ctx.font = '700 11px Inter, sans-serif';
            ctx.fillStyle = 'rgba(15, 23, 42, 0.72)';
            ctx.textAlign = 'center';
            ctx.fillText('Khối khí xác định', flaskCX, flaskCY + flaskRadius - 14);

            // 5. Vẽ nhiệt kế thủy ngân cắm trong bể nước
            drawThermometer(bathX + 20, bathY - 18, bathH - 12, currentTempC);

            requestAnimationFrame(drawSimulation);
        }

        // Vẽ bể nước điều nhiệt cùng viên đá lạnh hoặc cuộn dây gia nhiệt phản ứng theo nhiệt độ
        function drawWaterBath(x, y, w, h, celsius, time) {
            let waterColor;
            if (celsius <= 25) {
                const t = Math.max(0, (celsius + 10) / 35);
                waterColor = `rgba(${Math.round(56 + t * 25)}, ${Math.round(189 + t * 25)}, 248, 0.45)`;
            } else if (celsius <= 65) {
                const t = (celsius - 25) / 40;
                waterColor = `rgba(${Math.round(81 + t * 170)}, ${Math.round(214 - t * 25)}, ${Math.round(248 - t * 180)}, 0.48)`;
            } else {
                const t = Math.min(1, (celsius - 65) / 35);
                waterColor = `rgba(${Math.round(251 - t * 12)}, ${Math.round(189 - t * 110)}, ${Math.round(68 - t * 35)}, 0.52)`;
            }

            // Nước trong bể
            ctx.fillStyle = waterColor;
            ctx.fillRect(x + 3, y + 22, w - 6, h - 25);

            // Nếu nhiệt độ thấp (<= 10°C): vẽ các viên đá lạnh nổi trong bể
            if (celsius <= 10) {
                const icePositions = [
                    { rx: 0.25, ry: 0.14, size: 15 },
                    { rx: 0.74, ry: 0.16, size: 17 },
                    { rx: 0.80, ry: 0.30, size: 13 }
                ];
                icePositions.forEach((ice, idx) => {
                    const bob = Math.sin(time * 0.003 + idx) * 2;
                    const ix = x + w * ice.rx;
                    const iy = y + 24 + h * ice.ry + bob;
                    ctx.fillStyle = 'rgba(255, 255, 255, 0.85)';
                    ctx.strokeStyle = '#7dd3fc';
                    ctx.lineWidth = 1.5;
                    roundRect(ctx, ix, iy, ice.size, ice.size * 0.8, 3);
                    ctx.fill();
                    ctx.stroke();
                });
            }

            // Nếu nhiệt độ cao (> 35°C): vẽ cuộn dây điện trở gia nhiệt phát sáng đỏ cam ở đáy bể + bọt khí
            if (celsius > 35) {
                const glow = Math.min(1, (celsius - 35) / 55);
                ctx.strokeStyle = `rgba(239, 68, 68, ${0.45 + glow * 0.55})`;
                ctx.lineWidth = 4;
                ctx.beginPath();
                const coilY = y + h - 10;
                const coilStart = x + 24;
                const coilEnd = x + w - 24;
                const steps = 8;
                const stepW = (coilEnd - coilStart) / steps;
                ctx.moveTo(coilStart, coilY);
                for (let i = 0; i < steps; i++) {
                    const cx = coilStart + i * stepW + stepW / 2;
                    const cy = coilY + (i % 2 === 0 ? -5 : 5);
                    ctx.lineTo(cx, cy);
                }
                ctx.lineTo(coilEnd, coilY);
                ctx.stroke();

                // Bọt khí nổi lên khi nước nóng
                const bubbleCount = Math.floor((celsius - 35) / 8);
                ctx.fillStyle = 'rgba(255, 255, 255, 0.7)';
                for (let i = 0; i < bubbleCount; i++) {
                    const bx = x + 28 + ((i * 39) % (w - 56));
                    const prog = ((time * 0.0009 + i * 0.19) % 1);
                    const by = (y + h - 14) - prog * (h - 40);
                    ctx.beginPath();
                    ctx.arc(bx, by, 2.2 + (i % 2), 0, Math.PI * 2);
                    ctx.fill();
                }
            }

            // Thành bể thủy tinh
            ctx.strokeStyle = '#334155';
            ctx.lineWidth = 3;
            ctx.beginPath();
            ctx.moveTo(x, y);
            ctx.lineTo(x, y + h);
            ctx.lineTo(x + w, y + h);
            ctx.lineTo(x + w, y);
            ctx.stroke();

            // Chân đế điều nhiệt bên dưới
            ctx.fillStyle = celsius <= 10 ? '#0284c7' : (celsius > 35 ? '#ea580c' : '#475569');
            roundRect(ctx, x - 4, y + h + 4, w + 8, 22, 6);
            ctx.fill();

            ctx.fillStyle = '#ffffff';
            ctx.font = '700 11px Inter, sans-serif';
            ctx.textAlign = 'center';
            ctx.textBaseline = 'middle';
            const statusLabel = celsius <= 10 ? 'BỂ LÀM LẠNH NƯỚC ĐÁ' : (celsius > 35 ? 'BỂ ĐANG GIA NHIỆT' : 'BỂ ĐIỀU NHIỆT ỔN ĐỊNH');
            ctx.fillText(statusLabel, x + w / 2, y + h + 15);
        }

        // Vẽ nhiệt kế thủy ngân
        function drawThermometer(x, y, h, celsius) {
            ctx.fillStyle = '#ffffff';
            ctx.strokeStyle = '#334155';
            ctx.lineWidth = 1.8;
            roundRect(ctx, x - 4, y, 8, h, 4);
            ctx.fill();
            ctx.stroke();

            ctx.beginPath();
            ctx.arc(x, y + h, 8, 0, Math.PI * 2);
            ctx.fillStyle = '#ef4444';
            ctx.fill();
            ctx.stroke();

            // Cột thủy ngân đỏ (-10°C -> 100°C)
            const ratio = Math.max(0.08, Math.min(1, (celsius + 20) / 130));
            const colH = (h - 8) * ratio;
            ctx.fillStyle = '#ef4444';
            ctx.fillRect(x - 2, y + h - colH, 4, colH);

            ctx.font = '800 11px Inter, sans-serif';
            ctx.fillStyle = '#b91c1c';
            ctx.textAlign = 'left';
            ctx.fillText(`${Math.round(celsius)}°C`, x + 10, y + 14);
        }

        // Vẽ vạch chia thể tích trên ống mao dẫn
        function drawTubeScale(startX, usableLen, tubeTopY, minV, maxV) {
            ctx.font = '700 10px Inter, sans-serif';
            ctx.textAlign = 'center';
            ctx.textBaseline = 'bottom';

            for (let v = 260; v <= 380; v += 10) {
                const ratio = (v - minV) / (maxV - minV);
                const tickX = startX + ratio * usableLen;
                const isMajor = v % 20 === 0;
                const tickH = isMajor ? 8 : 4;

                ctx.strokeStyle = isMajor ? '#0f172a' : '#64748b';
                ctx.lineWidth = isMajor ? 1.5 : 1;
                ctx.beginPath();
                ctx.moveTo(tickX, tubeTopY);
                ctx.lineTo(tickX, tubeTopY + tickH);
                ctx.stroke();

                if (isMajor) {
                    ctx.fillStyle = '#334155';
                    ctx.fillText(`${v}`, tickX, tubeTopY - 4);
                }
            }
            ctx.fillStyle = '#475569';
            ctx.textAlign = 'left';
            ctx.fillText('(ml)', startX + usableLen + 8, tubeTopY - 4);
        }

        // Vẽ mũi tên áp suất khí quyển p0 = 1 atm
        function drawAtmospherePressure(mercRightX, tubeEndX, centerY) {
            const arrowStartX = tubeEndX + 16;
            const arrowEndX = Math.max(mercRightX + 10, tubeEndX - 18);
            if (arrowStartX - arrowEndX < 16) return;

            ctx.strokeStyle = '#047857';
            ctx.fillStyle = '#047857';
            ctx.lineWidth = 2.2;
            ctx.beginPath();
            ctx.moveTo(arrowStartX, centerY);
            ctx.lineTo(arrowEndX, centerY);
            ctx.stroke();

            ctx.beginPath();
            ctx.moveTo(arrowEndX, centerY);
            ctx.lineTo(arrowEndX + 7, centerY - 4.5);
            ctx.lineTo(arrowEndX + 7, centerY + 4.5);
            ctx.closePath();
            ctx.fill();

            ctx.font = '700 11px Inter, sans-serif';
            ctx.textAlign = 'right';
            ctx.fillText('p₀ = 1.00 atm', tubeEndX, centerY - 18);
        }

        // Màu khối khí theo nhiệt độ
        function getGasTint(celsius, alpha) {
            if (celsius <= 5) return `rgba(56, 189, 248, ${alpha})`;
            if (celsius <= 45) return `rgba(96, 165, 250, ${alpha})`;
            if (celsius <= 75) return `rgba(251, 191, 36, ${alpha})`;
            return `rgba(249, 115, 22, ${alpha})`;
        }

        // Hàm bo góc hình chữ nhật
        function roundRect(ctx, x, y, width, height, radius) {
            ctx.beginPath();
            ctx.moveTo(x + radius, y);
            ctx.lineTo(x + width - radius, y);
            ctx.quadraticCurveTo(x + width, y, x + width, y + radius);
            ctx.lineTo(x + width, y + height - radius);
            ctx.quadraticCurveTo(x + width, y + height, x + width - radius, y + height);
            ctx.lineTo(x + radius, y + height);
            ctx.quadraticCurveTo(x, y + height, x, y + height - radius);
            ctx.lineTo(x, y + radius);
            ctx.quadraticCurveTo(x, y, x + radius, y);
            ctx.closePath();
        }

        // Khởi chạy mô phỏng
        window.addEventListener('resize', resizeCanvas);
        window.onload = function () {
            resizeCanvas();
            initMolecules();
            updateReadouts(25);
            // Ghi sẵn trạng thái chuẩn 25°C để bảng dễ quan sát ngay
            records = [{ t: 25, T: 298, V: 298.0, ratio: 1.0 }];
            renderDataTable();
            requestAnimationFrame(drawSimulation);
        };
    </script>
</body>
</html>
```
