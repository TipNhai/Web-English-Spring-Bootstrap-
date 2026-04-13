<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>VocaMax - Luyện Tập Flashcard</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <style>
        :root {
            --primary: #6366f1;
            --success: #10b981;
            --danger: #f43f5e;
        }
        body {
            font-family: 'Outfit', sans-serif;
            background: linear-gradient(135deg, #1e1b4b 0%, #312e81 40%, #1a1a2e 100%);
            min-height: 100vh;
        }
        /* Navbar */
        .floating-nav {
            margin: 0.75rem 1rem;
            border-radius: 16px;
            background: rgba(255,255,255,0.08);
            backdrop-filter: blur(16px);
            border: 1px solid rgba(255,255,255,0.12);
        }
        .navbar-brand { color: white !important; }
        .nav-link { color: rgba(255,255,255,0.7) !important; }
        .nav-link:hover, .nav-link.active { color: white !important; }

        /* Progress */
        .progress-section {
            text-align: center;
            color: rgba(255,255,255,0.8);
            margin-bottom: 20px;
        }
        .progress-bar-custom {
            background: rgba(255,255,255,0.15);
            border-radius: 50px;
            height: 8px;
            overflow: hidden;
        }
        .progress-fill {
            height: 100%;
            background: linear-gradient(90deg, #6366f1, #10b981);
            border-radius: 50px;
            transition: width 0.5s ease;
        }

        /* Flashcard */
        .flashcard-scene {
            perspective: 1200px;
            width: 100%;
            max-width: 520px;
            height: 340px;
            margin: 0 auto;
            cursor: pointer;
        }
        .flashcard {
            width: 100%;
            height: 100%;
            position: relative;
            transform-style: preserve-3d;
            transition: transform 0.65s cubic-bezier(0.4, 0.2, 0.2, 1);
        }
        .flashcard.flipped { transform: rotateY(180deg); }
        .card-face {
            position: absolute;
            width: 100%;
            height: 100%;
            backface-visibility: hidden;
            -webkit-backface-visibility: hidden;
            border-radius: 28px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            padding: 30px;
            text-align: center;
        }
        .card-front {
            background: rgba(255,255,255,0.97);
            box-shadow: 0 20px 60px rgba(0,0,0,0.3), 0 0 0 1px rgba(255,255,255,0.2);
        }
        .card-back {
            background: linear-gradient(145deg, #6366f1 0%, #818cf8 100%);
            transform: rotateY(180deg);
            box-shadow: 0 20px 60px rgba(99,102,241,0.4);
        }
        .word-display {
            font-size: clamp(2rem, 8vw, 3.5rem);
            font-weight: 800;
            color: #1e1b4b;
            letter-spacing: -1px;
            line-height: 1.1;
        }
        .pos-badge {
            font-size: 0.75rem;
            background: linear-gradient(135deg, #6366f1, #818cf8);
            color: white;
            padding: 4px 14px;
            border-radius: 20px;
            font-weight: 600;
            letter-spacing: 0.5px;
            text-transform: uppercase;
            margin-bottom: 12px;
        }
        .back-definition {
            color: rgba(255,255,255,0.95);
            font-size: 1.1rem;
            font-weight: 600;
            line-height: 1.4;
            margin-bottom: 15px;
            padding-bottom: 15px;
            border-bottom: 1px solid rgba(255,255,255,0.2);
            width: 100%;
        }
        .back-examples {
            width: 100%;
            display: flex;
            flex-direction: column;
            gap: 12px;
            text-align: left;
            overflow-y: auto;
            padding-right: 5px;
        }
        .example-item {
            background: rgba(255,255,255,0.1);
            padding: 10px 14px;
            border-radius: 12px;
            border-left: 3px solid #10b981;
        }
        .example-sentence {
            color: #fff;
            font-size: 0.95rem;
            font-weight: 500;
            line-height: 1.4;
            margin-bottom: 2px;
        }
        .example-translation {
            color: rgba(255,255,255,0.7);
            font-size: 0.85rem;
            font-style: italic;
        }
        .flip-hint {
            font-size: 0.8rem;
            color: rgba(99,102,241,0.6);
            margin-top: 10px;
        }
        /* Buttons */
        .action-btns {
            max-width: 520px;
            margin: 24px auto 0;
        }
        .btn-forgot {
            background: rgba(244,63,94,0.12);
            color: #f43f5e;
            border: 2px solid rgba(244,63,94,0.25);
            border-radius: 16px;
            padding: 16px;
            font-size: 1rem;
            font-weight: 700;
            transition: all 0.3s ease;
            flex: 1;
        }
        .btn-forgot:hover, .btn-forgot:not(:disabled):active {
            background: rgba(244,63,94,0.2);
            border-color: #f43f5e;
            color: #f43f5e;
            transform: scale(1.03);
        }
        .btn-remember {
            background: linear-gradient(135deg, #10b981, #059669);
            color: white;
            border: none;
            border-radius: 16px;
            padding: 16px;
            font-size: 1rem;
            font-weight: 700;
            transition: all 0.3s ease;
            flex: 1;
            box-shadow: 0 6px 20px rgba(16,185,129,0.3);
        }
        .btn-remember:hover, .btn-remember:not(:disabled):active {
            transform: scale(1.03);
            box-shadow: 0 10px 30px rgba(16,185,129,0.45);
        }
        .btn-audio {
            background: rgba(99,102,241,0.1);
            border: 2px solid rgba(99,102,241,0.25);
            color: #818cf8;
            border-radius: 50px;
            padding: 8px 20px;
            font-size: 0.88rem;
            font-weight: 600;
            margin-top: 14px;
            transition: all 0.2s;
        }
        .btn-audio:hover {
            background: rgba(99,102,241,0.2);
            border-color: var(--primary);
            color: var(--primary);
        }
        /* Box Level Indicator */
        .box-indicator {
            display: flex;
            justify-content: center;
            gap: 6px;
            margin-top: 16px;
        }
        .box-dot {
            width: 10px;
            height: 10px;
            border-radius: 50%;
            background: rgba(255,255,255,0.2);
            transition: all 0.3s ease;
        }
        .box-dot.active { background: #10b981; transform: scale(1.3); }
        /* Feedback overlay */
        .feedback-overlay {
            position: fixed;
            top: 0; left: 0; right: 0; bottom: 0;
            display: flex;
            align-items: center;
            justify-content: center;
            z-index: 1000;
            pointer-events: none;
            opacity: 0;
            transition: opacity 0.3s;
        }
        .feedback-text {
            font-size: 3rem;
            font-weight: 800;
            padding: 20px 40px;
            border-radius: 24px;
            color: white;
        }
        /* Complete screen */
        .complete-screen {
            text-align: center;
            color: white;
            padding: 40px 20px;
        }
        .complete-screen .trophy { font-size: 5rem; }

        /* Toast */
        #toast-container {
            position: fixed;
            bottom: 24px;
            right: 24px;
            z-index: 9999;
            display: flex;
            flex-direction: column;
            gap: 10px;
        }
        .toast-msg {
            padding: 14px 20px;
            border-radius: 14px;
            color: white;
            font-weight: 600;
            font-size: 0.9rem;
            box-shadow: 0 8px 24px rgba(0,0,0,0.2);
            animation: slideUp 0.3s ease;
            max-width: 320px;
        }
        .toast-success { background: linear-gradient(135deg, #10b981, #059669); }
        .toast-error { background: linear-gradient(135deg, #f43f5e, #e11d48); }
        .toast-info { background: linear-gradient(135deg, #6366f1, #818cf8); }
        @keyframes slideUp {
            from { transform: translateY(20px); opacity: 0; }
            to { transform: translateY(0); opacity: 1; }
        }
        /* Filter Section Glassmorphism */
        .filter-section {
            background: rgba(255, 255, 255, 0.05);
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 20px;
            padding: 20px;
            margin-bottom: 25px;
            color: white;
        }
        .filter-section .form-label { color: rgba(255, 255, 255, 0.7) !important; font-size: 0.75rem; }
        .filter-section .form-control, .filter-section .form-select {
            background: rgba(255, 255, 255, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.2);
            color: white;
            border-radius: 12px;
        }
        .filter-section .form-control::placeholder { color: rgba(255, 255, 255, 0.4); }
        .filter-section option { background: #1e1b4b; color: white; }
        
        @media (max-width: 576px) {
            .flashcard-scene { height: 280px; }
            .word-display { font-size: 2rem; }
        }
    </style>
</head>
<body>
    <!-- Navbar -->
    <nav class="navbar navbar-expand-lg floating-nav fixed-top shadow-sm">
        <div class="container-fluid px-4">
            <a class="navbar-brand fw-bold" href="/"><i class="bi bi-lightning-charge-fill me-2"></i>VocaMax</a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav"
                    style="border-color:rgba(255,255,255,0.3);">
                <span class="navbar-toggler-icon" style="filter:invert(1);"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav ms-auto fw-medium">
                    <li class="nav-item"><a class="nav-link" href="/"><i class="bi bi-collection me-1"></i>Từ vựng</a></li>
                    <li class="nav-item"><a class="nav-link active" href="/flashcards"><i class="bi bi-card-text me-1"></i>Flashcard</a></li>
                </ul>
            </div>
        </div>
    </nav>

    <!-- Main Content -->
    <div class="container" style="margin-top: 100px; padding-bottom: 60px; max-width: 640px;">

        <!-- Filter Section -->
        <div class="filter-section shadow-sm" id="configSection">
            <h5 class="fw-bold mb-3"><i class="bi bi-sliders2-vertical me-2"></i>Cấu hình luyện tập</h5>
            <div class="row g-2">
                <div class="col-md-5">
                    <label class="form-label fw-semibold">Gõ từ cần ôn</label>
                    <input type="text" id="filterSearch" class="form-control form-control-sm" placeholder="Tìm từ cụ thể...">
                </div>
                <div class="col-md-4">
                    <label class="form-label fw-semibold">Chủ đề</label>
                    <select id="filterTopic" class="form-select form-select-sm">
                        <option value="">Tất cả chủ đề</option>
                        <c:forEach var="topic" items="${topics}">
                            <option value="${topic.id}">${topic.name}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-md-3">
                    <label class="form-label fw-semibold">Loại từ</label>
                    <select id="filterPOS" class="form-select form-select-sm">
                        <option value="">Tất cả</option>
                        <c:forEach var="pos" items="${posTypes}">
                            <option value="${pos.name()}">${pos.displayName}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-md-4">
                    <label class="form-label fw-semibold">Từ ngày</label>
                    <input type="date" id="filterDateStart" class="form-control form-control-sm">
                </div>
                <div class="col-md-4">
                    <label class="form-label fw-semibold">Hộp học</label>
                    <select id="filterProgress" class="form-select form-select-sm">
                        <option value="">Tất cả các hộp</option>
                        <option value="1">Box 1 (Từ mới/Cần học)</option>
                        <option value="2">Box 2</option>
                        <option value="3">Box 3</option>
                        <option value="4">Box 4</option>
                        <option value="5">Box 5 (Đã thuộc)</option>
                    </select>
                </div>
                <div class="col-md-4 d-flex align-items-end">
                    <button class="btn btn-primary btn-pill w-100 shadow-sm" onclick="startNewSession()">
                        <i class="bi bi-play-fill me-1"></i> Bắt đầu học
                    </button>
                </div>
            </div>
        </div>

        <!-- Title + Progress -->
        <div class="progress-section" id="progressSection" style="display:none;">
            <div class="d-flex justify-content-between align-items-center mb-2">
                <h2 class="fw-bold m-0" style="color:white; font-size:1.2rem;">🎯 Đang luyện tập</h2>
                <button class="btn btn-sm btn-link text-white-50 p-0 text-decoration-none" onclick="stopSession()">
                    <i class="bi bi-x-circle me-1"></i> Thoát
                </button>
            </div>
            <p class="mb-2" style="font-size:0.85rem; opacity:0.7;" id="progressText">Đang chuẩn bị...</p>
            <div class="progress-bar-custom">
                <div class="progress-fill" id="progressFill" style="width: 0%"></div>
            </div>
        </div>

        <!-- Flashcard Area -->
        <div id="flashcardArea" style="display:none;">
            <div class="flashcard-scene" onclick="flipCard()" id="flashcardScene">
                <div class="flashcard" id="flashcard">
                    <div class="card-face card-front" id="cardFront">
                        <span class="pos-badge" id="frontPOS" style="display:none;">noun</span>
                        <div class="word-display" id="frontWord">Đang tải...</div>
                        <button class="btn btn-audio mt-3" onclick="event.stopPropagation(); playAudio()" id="btnAudio">
                            🔊 Phát âm
                        </button>
                        <div class="flip-hint">Nhấp để lật thẻ</div>
                    </div>
                    <div class="card-face card-back">
                        <div class="back-definition" id="backDefinition">—</div>
                        <div class="back-examples" id="backExamples"></div>
                    </div>
                </div>
            </div>

            <!-- Box Level -->
            <div class="box-indicator" id="boxIndicator">
                <div class="box-dot" id="dot1"></div>
                <div class="box-dot" id="dot2"></div>
                <div class="box-dot" id="dot3"></div>
                <div class="box-dot" id="dot4"></div>
                <div class="box-dot" id="dot5"></div>
            </div>

            <!-- Action Buttons -->
            <div class="action-btns d-flex gap-3" id="actionBtns">
                <button class="btn-forgot" id="btnForgot" onclick="submitReview(false)">
                    ❌ Quên
                </button>
                <button class="btn-remember" id="btnRemember" onclick="submitReview(true)">
                    ✅ Nhớ rồi!
                </button>
            </div>
        </div>

        <!-- Màn hình hoàn thành -->
        <div id="completeScreen" class="complete-screen" style="display:none;">
            <div class="trophy">🏆</div>
            <h2 class="fw-bold mt-3" style="color:white;">Hoàn thành!</h2>
            <p style="color:rgba(255,255,255,0.7);">Bạn đã ôn xong <strong id="totalReviewed">0</strong> từ hôm nay.</p>
            <div class="mt-4 d-flex flex-column gap-3 align-items-center">
                <button class="btn btn-light rounded-pill px-4 py-2 fw-semibold" onclick="restartSession()">
                    🔄 Ôn lại từ đầu
                </button>
                <a href="/" class="btn btn-outline-light rounded-pill px-4 py-2 fw-semibold">
                    📚 Về trang từ vựng
                </a>
            </div>
        </div>
    </div>

    <!-- Feedback overlay -->
    <div class="feedback-overlay" id="feedbackOverlay">
        <div class="feedback-text" id="feedbackText"></div>
    </div>

    <!-- Toast -->
    <div id="toast-container"></div>

    <script>
        var words = [];
        var currentIndex = 0;
        var initialTotal = 0;
        var isFlipped = false;

        function startNewSession() {
            const query = document.getElementById('filterSearch').value;
            const topicId = document.getElementById('filterTopic').value;
            const pos = document.getElementById('filterPOS').value;
            const date = document.getElementById('filterDateStart').value;
            const box = document.getElementById('filterProgress').value;

            let url = `/api/words/search?shuffle=true&query=\${encodeURIComponent(query)}`;
            if (topicId) url += '&topicId=' + topicId;
            if (pos) url += '&pos=' + pos;
            if (date) url += '&startDate=' + date;
            if (box) url += '&boxLevel=' + box;

            showToast('Đang khởi tạo phiên học...', 'info');
            
            fetch(url)
                .then(res => res.json())
                .then(data => {
                    if (data && data.length > 0) {
                        words = data;
                        initialTotal = words.length;
                        currentIndex = 0;
                        
                        document.getElementById('configSection').style.display = 'none';
                        document.getElementById('progressSection').style.display = 'block';
                        document.getElementById('flashcardArea').style.display = 'block';
                        document.getElementById('completeScreen').style.display = 'none';
                        
                        showCurrentCard();
                        updateProgress();
                    } else {
                        Swal.fire('Thông báo', 'Không tìm thấy từ vựng nào phù hợp với bộ lọc của bạn!', 'info');
                    }
                })
                .catch(err => showToast('Lỗi tải dữ liệu: ' + err.message, 'error'));
        }

        function stopSession() {
            Swal.fire({
                title: 'Xác nhận thoát?',
                text: "Tiến độ phiên học này sẽ không được lưu (nhưng kết quả 'Đã nhớ' đã được ghi nhận vào hệ thống).",
                icon: 'question',
                showCancelButton: true,
                confirmButtonText: 'Thoát',
                cancelButtonText: 'Hủy'
            }).then((result) => {
                if (result.isConfirmed) {
                    location.reload();
                }
            });
        }

        function showCurrentCard() {
            if (words.length === 0) {
                showComplete();
                return;
            }
            
            // Đảm bảo currentIndex không vượt quá mảng
            if (currentIndex >= words.length) {
                currentIndex = 0;
            }

            var w = words[currentIndex];
            isFlipped = false;
            document.getElementById('flashcard').classList.remove('flipped');

            document.getElementById('frontWord').textContent = w.text || '—';
            var posEl = document.getElementById('frontPOS');
            if (w.partOfSpeech) {
                posEl.textContent = w.partOfSpeech;
                posEl.style.display = '';
            } else {
                posEl.style.display = 'none';
            }

            document.getElementById('backDefinition').textContent = w.definition || '(Chưa có định nghĩa)';

            // Render examples (max 3)
            var examplesContainer = document.getElementById('backExamples');
            examplesContainer.innerHTML = '';
            if (w.examples && w.examples.length > 0) {
                var displayExamples = w.examples.slice(0, 3);
                displayExamples.forEach(ex => {
                    var item = document.createElement('div');
                    item.className = 'example-item';
                    item.innerHTML = `
                        <div class="example-sentence">\${ex.sentence}</div>
                        <div class="example-translation">\${ex.translation}</div>
                    `;
                    examplesContainer.appendChild(item);
                });
            }

            setButtonsEnabled(true);
        }

        function updateProgress() {
            const currentTotal = words.length;
            const finishedCount = initialTotal - currentTotal;
            const pct = initialTotal === 0 ? 0 : Math.round((finishedCount / initialTotal) * 100);
            
            document.getElementById('progressFill').style.width = pct + '%';
            document.getElementById('progressText').textContent = 
                `Còn \${currentTotal} từ cần học (Đã thuộc \${finishedCount}/\${initialTotal})`;
        }

        function flipCard() {
            isFlipped = !isFlipped;
            document.getElementById('flashcard').classList.toggle('flipped', isFlipped);
        }

        function playAudio() {
            if (words.length === 0) return;
            var text = words[currentIndex].text;
            if ('speechSynthesis' in window) {
                window.speechSynthesis.cancel();
                var utter = new SpeechSynthesisUtterance(text);
                utter.lang = 'en-US';
                utter.rate = 0.9;
                utter.volume = 1.0; // Set volume to maximum
                utter.pitch = 1.0;
                window.speechSynthesis.speak(utter);
            }
        }

        function submitReview(remembered) {
            if (words.length === 0) return;
            var wordId = words[currentIndex].id;

            setButtonsEnabled(false);
            showFeedback(remembered);

            // Gửi kết quả về server (vẫn lưu tiến độ thực tế)
            fetch('/api/review', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ wordId: wordId, remembered: remembered })
            })
            .then(r => r.json())
            .then(data => {
                if (data.success) {
                    updateBoxDots(data.boxLevel);
                    // Nếu "Nhớ rồi", xóa khỏi danh sách học phiên này
                    if (remembered) {
                        words.splice(currentIndex, 1);
                        // Không tăng currentIndex vì từ hiện tại đã bị xóa, từ tiếp theo sẽ tự nhảy vào index này
                    } else {
                        // Nếu quên, chuyển sang từ tiếp theo (duyệt vòng tròn)
                        currentIndex = (currentIndex + 1) % words.length;
                    }
                }
            })
            .catch(() => showToast('Lỗi kết nối!', 'error'))
            .finally(() => {
                updateProgress();
                setTimeout(() => {
                    showCurrentCard();
                }, 600);
            });
        }

        function setButtonsEnabled(enabled) {
            document.getElementById('btnForgot').disabled = !enabled;
            document.getElementById('btnRemember').disabled = !enabled;
        }

        function showFeedback(remembered) {
            var overlay = document.getElementById('feedbackOverlay');
            var text = document.getElementById('feedbackText');
            text.textContent = remembered ? '✅' : '❌';
            text.style.background = remembered ? 'rgba(16,185,129,0.95)' : 'rgba(244,63,94,0.95)';
            overlay.style.opacity = '1';
            setTimeout(() => { overlay.style.opacity = '0'; }, 500);
        }

        function updateBoxDots(boxLevel) {
            for (var i = 1; i <= 5; i++) {
                var dot = document.getElementById('dot' + i);
                if (dot) dot.classList.toggle('active', i <= boxLevel);
            }
        }

        function showComplete() {
            document.getElementById('flashcardArea').style.display = 'none';
            document.getElementById('progressSection').style.display = 'none';
            document.getElementById('completeScreen').style.display = 'block';
            document.getElementById('totalReviewed').textContent = initialTotal;
        }

        function restartSession() {
            location.reload();
        }

        function showToast(message, type) {
            var container = document.getElementById('toast-container');
            var toast = document.createElement('div');
            toast.className = 'toast-msg toast-' + (type || 'success');
            toast.textContent = message;
            container.appendChild(toast);
            setTimeout(function() {
                toast.style.opacity = '0';
                setTimeout(function() { toast.remove(); }, 400);
            }, 3000);
        }
    </script>
</body>
</html>
