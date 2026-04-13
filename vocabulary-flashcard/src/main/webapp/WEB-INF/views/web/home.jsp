<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>VocaMax - Quản lý Từ vựng & Chủ đề</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        :root { --primary: #6366f1; --primary-light: #818cf8; --danger: #f43f5e; --success: #10b981; --bg: #f8fafc; }
        body { font-family: 'Outfit', sans-serif; background-color: var(--bg); color: #1e293b; }
        .glass-nav { background: rgba(255, 255, 255, 0.8); backdrop-filter: blur(12px); border-bottom: 1px solid rgba(0,0,0,0.05); }
        .card-custom { border: none; border-radius: 20px; box-shadow: 0 10px 25px -5px rgba(0,0,0,0.05); transition: transform 0.2s; background: white; }
        .card-custom:hover { transform: translateY(-5px); }
        .btn-pill { border-radius: 50px; padding: 8px 24px; font-weight: 600; }
        .badge-topic { background: #e0e7ff; color: #4338ca; border-radius: 6px; padding: 4px 10px; font-size: 0.75rem; margin-right: 5px; }
        .filter-section { background: white; border-radius: 20px; padding: 25px; margin-bottom: 30px; box-shadow: 0 4px 15px rgba(0,0,0,0.03); }
        .example-item { background: #f1f5f9; border-radius: 12px; padding: 15px; margin-bottom: 10px; position: relative; }
        .btn-remove-ex { position: absolute; top: 10px; right: 10px; color: var(--danger); }
        .topic-manage-item { display: flex; justify-content: space-between; align-items: center; padding: 12px 15px; background: #f8fafc; border-radius: 12px; margin-bottom: 8px; }
        #debugLog { position: fixed; bottom: 10px; left: 10px; max-width: 300px; max-height: 200px; overflow: auto; background: rgba(0,0,0,0.8); color: lime; font-family: monospace; font-size: 10px; z-index: 9999; padding: 10px; border-radius: 5px; display: none; }
        
        /* New Styles for Detail View & Audio */
        .card-custom { cursor: pointer; }
        .btn-speak-mini { 
            width: 32px; height: 32px; border-radius: 50%; display: inline-flex; 
            align-items: center; justify-content: center; background: #e0e7ff; 
            color: var(--primary); border: none; transition: all 0.2s;
        }
        .btn-speak-mini:hover { background: var(--primary); color: white; transform: scale(1.1); }
        .detail-word { font-size: 2.5rem; font-weight: 800; color: #1e1b4b; margin-bottom: 8px; }
        .detail-pos { display: inline-block; background: #e0e7ff; color: #4338ca; padding: 4px 12px; border-radius: 50px; font-weight: 600; font-size: 0.85rem; margin-bottom: 15px; text-transform: uppercase; }
        .detail-meaning { font-size: 1.25rem; font-weight: 500; color: #475569; border-left: 4px solid var(--primary); padding-left: 15px; margin-bottom: 25px; }
        .detail-example-item { background: #f8fafc; border-radius: 15px; padding: 15px; margin-bottom: 12px; border-left: 3px solid var(--success); }
        .detail-example-sentence { font-weight: 600; color: #1e293b; margin-bottom: 4px; }
        .detail-example-translation { color: #64748b; font-style: italic; font-size: 0.95rem; }
        .btn-speak-large { width: 48px; height: 48px; border-radius: 50%; background: var(--primary); color: white; display: flex; align-items: center; justify-content: center; font-size: 1.5rem; border: none; box-shadow: 0 4px 12px rgba(99, 102, 241, 0.4); transition: all 0.2s; }
        .btn-speak-large:hover { transform: scale(1.05); background: var(--primary-light); }
    </style>
</head>
<body>
    <nav class="navbar navbar-expand-lg glass-nav sticky-top">
        <div class="container">
            <a class="navbar-brand fw-bold text-primary" href="/"><i class="bi bi-lightning-charge-fill me-2"></i>VocaMax</a>
            <div class="ms-auto d-flex align-items-center flex-wrap gap-2 justify-content-end py-2">
                <div class="form-check me-1 me-md-2">
                    <input class="form-check-input" type="checkbox" id="checkAll">
                    <label class="form-check-label small fw-bold d-none d-md-inline-block" for="checkAll">Tất cả</label>
                </div>
                <button id="btnAssignTopic" class="btn btn-outline-primary btn-pill shadow-sm px-2 px-md-3" title="Gán chủ đề cho các mục đã chọn">
                    <i class="bi bi-tags-fill"></i> <span class="d-none d-md-inline">Gán chủ đề</span>
                </button>
                <button id="btnDelete" class="btn btn-outline-danger btn-pill shadow-sm px-2 px-md-3" title="Xóa các mục đã chọn">
                    <i class="bi bi-trash-fill"></i> <span class="d-none d-md-inline">Xóa đã chọn</span>
                </button>
                <a href="/flashcards" class="btn btn-outline-primary btn-pill px-2 px-md-3">
                    <i class="bi bi-play-circle-fill d-md-none"></i> <span class="d-none d-md-inline">Luyện tập</span>
                </a>
                <button class="btn btn-primary btn-pill shadow-sm px-2 px-md-3" onclick="openAddWordModal()">
                    <i class="bi bi-plus-lg d-md-none"></i> <span class="d-none d-md-inline">Thêm từ vựng</span>
                </button>
            </div>
        </div>
    </nav>

    <div class="container py-5">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h2 class="fw-bold m-0 text-dark">📚 Thư viện của tôi</h2>
            <button class="btn btn-light btn-pill border" onclick="openManageTopicModal()"><i class="bi bi-tags me-2"></i>Chủ đề</button>
        </div>

        <div class="filter-section px-3 px-md-4 shadow-sm">
            <div class="row g-2 g-lg-3">
                <div class="col-12 col-lg-4"><label class="form-label fw-semibold small text-muted mb-1">Tìm kiếm</label><input type="text" id="filterSearch" class="form-control" placeholder="Từ vựng..." onkeyup="debouncedSearch()"></div>
                <div class="col-6 col-md-3 col-lg-2"><label class="form-label fw-semibold small text-muted mb-1">Chủ đề</label>
                    <select id="filterTopic" class="form-select" onchange="currentPage=0; runSearch()">
                        <option value="">Tất cả</option>
                        <c:forEach var="topic" items="${topics}">
                            <option value="${topic.id}">${topic.name}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-6 col-md-3 col-lg-2"><label class="form-label fw-semibold small text-muted mb-1">Loại từ</label>
                    <select id="filterPOS" class="form-select" onchange="currentPage=0; runSearch()">
                        <option value="">Tất cả</option>
                        <c:forEach var="pos" items="${posTypes}">
                            <option value="${pos.name()}">${pos.displayName}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-6 col-md-3 col-lg-2"><label class="form-label fw-semibold small text-muted mb-1">Từ ngày</label><input type="date" id="filterDateStart" class="form-control" onchange="currentPage=0; runSearch()"></div>
                <div class="col-6 col-md-3 col-lg-2"><label class="form-label fw-semibold small text-muted mb-1">Hộp học</label><select id="filterProgress" class="form-select" onchange="currentPage=0; runSearch()"><option value="">Tất cả</option><option value="1">Box 1</option><option value="5">Box 5</option></select></div>
            </div>
        </div>

        <div id="wordList" class="row row-cols-1 row-cols-md-3 g-4"></div>
        <div id="noResults" class="text-center py-5 d-none"><p class="text-muted">Không tìm thấy kết quả.</p></div>
        
        <!-- Pagination Nav -->
        <nav aria-label="Page navigation" class="mt-5">
            <ul id="paginationNav" class="pagination justify-content-center"></ul>
        </nav>
    </div>

    <!-- Modals -->
    <div class="modal fade" id="wordModal" tabindex="-1">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content border-0" style="border-radius: 20px;">
                <div class="modal-header border-0 p-4"><h5 class="modal-title fw-bold" id="wordModalTitle">Thêm từ vựng</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
                <div class="modal-body p-4">
                    <form:form id="wordForm" modelAttribute="word">
                        <form:hidden path="id" id="wordId"/>
                        <!-- Validation Alert -->
                        <div id="validationAlert" class="alert alert-danger alert-dismissible fade show" style="display: none; border-radius: 12px;">
                            <h6 class="fw-bold"><i class="bi bi-exclamation-triangle-fill me-2"></i>Vui lòng kiểm tra lại:</h6>
                            <ul id="validationErrors" class="mb-0 small ps-3"></ul>
                        </div>
                        <div class="row g-3">
                            <div class="col-md-6"><label class="form-label fw-bold small">Từ vựng *</label><form:input path="text" id="wordText" class="form-control" required="required" /></div>
                            <div class="col-md-6"><label class="form-label fw-bold small">Loại từ</label>
                                <form:select path="partOfSpeech" id="wordPOS" class="form-select">
                                    <form:options items="${posTypes}" itemLabel="displayName" />
                                </form:select>
                            </div>
                            <div class="col-12"><label class="form-label fw-bold small">Nghĩa *</label><form:textarea path="definition" id="wordDefinition" class="form-control" required="required" /></div>
                            <div class="col-12"><label class="form-label fw-bold small">Chủ đề</label>
                                <div id="topicCheckboxes" class="d-flex flex-wrap gap-2 p-2 bg-light rounded">
                                    <form:checkboxes path="topics" items="${topics}" itemValue="id" itemLabel="name" cssClass="form-check-input topic-cb" element="div class='form-check me-3 mb-2'" />
                                </div>
                            </div>
                            <div class="col-12"><div class="d-flex justify-content-between mb-2"><label class="form-label fw-bold small">Ví dụ</label><button type="button" class="btn btn-sm btn-outline-primary" onclick="addExampleRow()">Thêm ví dụ</button></div><div id="examplesContainer"></div></div>
                        </div>
                    </form:form>
                </div>
                <div class="modal-footer border-0 p-4"><button type="button" class="btn btn-primary btn-pill" onclick="saveWord()">Lưu</button></div>
            </div>
        </div>
    </div>

    <div class="modal fade" id="topicModal" tabindex="-1">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0" style="border-radius: 20px;">
                <div class="modal-header border-0 p-4"><h5 class="modal-title fw-bold">Chủ đề</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
                <div class="modal-body p-4">
                    <div class="input-group mb-3"><input type="text" id="newTopicName" class="form-control" placeholder="Tên chủ đề..."><button class="btn btn-primary" onclick="createTopic()">Thêm</button></div>
                    <div id="topicList">
                        <c:forEach var="topic" items="${topics}">
                            <div class="topic-manage-item">
                                <span class="fw-semibold">${topic.name}</span>
                                <div>
                                    <button class="btn btn-sm btn-outline-primary me-1" onclick="openEditTopicModal(${topic.id}, '${topic.name}')"><i class="bi bi-pencil"></i></button>
                                    <button class="btn btn-sm btn-outline-danger" onclick="deleteTopic(${topic.id})"><i class="bi bi-trash"></i></button>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="modal fade" id="editTopicModal" tabindex="-1" style="z-index: 1060;">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0" style="border-radius: 20px; box-shadow: 0 15px 35px rgba(0,0,0,0.2);">
                <div class="modal-header border-0 p-4 pb-0">
                    <h5 class="modal-title fw-bold">Sửa tên chủ đề</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4">
                    <input type="hidden" id="editTopicId">
                    <div class="form-group">
                        <label class="form-label small fw-bold">Tên chủ đề mới</label>
                        <input type="text" id="editTopicName" class="form-control" placeholder="Nhập tên chủ đề...">
                    </div>
                    <button class="btn btn-primary btn-pill mt-4 w-100" onclick="updateTopic()">Lưu thay đổi</button>
                </div>
            </div>
        </div>
    </div>

    <div class="modal fade" id="bulkTopicModal" tabindex="-1">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0" style="border-radius: 20px;">
                <div class="modal-header border-0 p-4"><h5 class="modal-title fw-bold">Gán chủ đề hàng loạt</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
                <div class="modal-body p-4">
                    <label class="form-label fw-bold small">Chọn chủ đề</label>
                    <select id="bulkTopicSelect" class="form-select">
                        <c:forEach var="topic" items="${topics}">
                            <option value="${topic.id}">${topic.name}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="modal-footer border-0 p-4"><button type="button" class="btn btn-primary btn-pill" onclick="assignBulkTopic()">Xác nhận</button></div>
            </div>
        </div>
    </div>

    <!-- Detail Word Modal -->
    <div class="modal fade" id="detailModal" tabindex="-1">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0" style="border-radius: 24px; box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);">
                <div class="modal-header border-0 p-4 pb-0">
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4 pt-0">
                    <div class="text-center mb-4">
                        <div class="detail-word" id="detailWordText">Word</div>
                        <div id="detailWordPOS" class="detail-pos">Noun</div>
                        <div class="d-flex justify-content-center">
                            <button class="btn-speak-large" id="btnSpeakLarge" onclick="speakFromDetail()">
                                <i class="bi bi-volume-up-fill"></i>
                            </button>
                        </div>
                    </div>
                    
                    <div class="mb-4">
                        <label class="form-label fw-bold small text-muted text-uppercase mb-2">Định nghĩa</label>
                        <div class="detail-meaning" id="detailDefinition">Definition goes here...</div>
                    </div>
                    
                    <div id="detailExamplesSection">
                        <label class="form-label fw-bold small text-muted text-uppercase mb-2">Ví dụ</label>
                        <div id="detailExamplesContainer">
                            <!-- Examples will be loaded here -->
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        let searchTimeout = null;
        let currentPage = 0;

        document.addEventListener('DOMContentLoaded', () => {
            console.log('App started');
            runSearch();
        });

        function debouncedSearch() { 
            clearTimeout(searchTimeout); 
            currentPage = 0; // Reset to page 1 for new search
            searchTimeout = setTimeout(runSearch, 500); 
        }

        async function runSearch(page = null) {
            if (page !== null) {
                currentPage = page;
            }
            
            const query = document.getElementById('filterSearch').value;
            const topicId = document.getElementById('filterTopic').value;
            const pos = document.getElementById('filterPOS').value;
            const date = document.getElementById('filterDateStart').value;
            const box = document.getElementById('filterProgress').value;

            let url = '/api/words/search?page=' + currentPage + '&query=' + encodeURIComponent(query);
            if (topicId) url += '&topicId=' + topicId;
            if (pos) url += '&pos=' + pos;
            if (date) url += '&startDate=' + date;
            if (box) url += '&boxLevel=' + box;

            try {
                const res = await fetch(url);
                const data = await res.json();
                renderWords(data.content);
                renderPagination(data);
            } catch (err) { console.log('Search Error: ' + err.message); }
        }

        function renderWords(words) {
            const container = document.getElementById('wordList');
            const noRes = document.getElementById('noResults');
            container.innerHTML = '';
            
            if (!words || words.length === 0) { 
                noRes.classList.remove('d-none'); 
                return; 
            }
            noRes.classList.add('d-none');

            words.forEach(w => {
                const card = document.createElement('div');
                card.className = 'col-md-6 col-lg-4 mb-4';
                card.id = 'card-' + w.id;
                
                const tTags = (w.topics || []).map(t => `<span class="badge-topic">#\${t.name}</span>`).join('');
                // Only show 1 example on the card to keep it clean, the rest in modal
                const exLimit = (w.examples || []).slice(0, 1);
                const exList = exLimit.map(ex => `<li class="small text-muted">\${ex.sentence}</li>`).join('');

                card.innerHTML = `
                    <div class="card card-custom h-100 p-4" onclick="handleCardClick(event, \${w.id})">
                        <div class="d-flex justify-content-between align-items-start mb-3">
                            <div class="form-check">
                                <input class="form-check-input word-checkbox" type="checkbox" value="\${w.id}" name="checkList" onclick="event.stopPropagation()">
                                <span class="badge bg-primary-subtle text-primary rounded-pill small ms-2">\${w.partOfSpeech || ''}</span>
                            </div>
                            <div class="d-flex align-items-center gap-2">
                                <button class="btn-speak-mini" onclick="event.stopPropagation(); speak('\${w.text.replace(/'/g, "\\'")}')" title="Phát âm">
                                    <i class="bi bi-volume-up-fill"></i>
                                </button>
                                <div class="dropdown">
                                    <button class="btn btn-link text-muted p-0" data-bs-toggle="dropdown" onclick="event.stopPropagation()"><i class="bi bi-three-dots-vertical"></i></button>
                                    <ul class="dropdown-menu dropdown-menu-end shadow-sm border-0">
                                        <li><a class="dropdown-item" href="#" onclick="openEditWordModal(\${w.id}); return false;"><i class="bi bi-pencil me-2"></i>Sửa</a></li>
                                        <li><hr class="dropdown-divider"></li>
                                        <li><a class="dropdown-item text-danger btn-delete-word" href="#" data-id="\${w.id}" onclick="event.stopPropagation(); return false;"><i class="bi bi-trash me-2"></i>Xóa</a></li>
                                    </ul>
                                </div>
                            </div>
                        </div>
                        <h4 class="fw-bold text-primary mb-1">\${w.text}</h4>
                        <p class="text-secondary small mb-3 text-truncate-2" style="display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; height: 3em;">\${w.definition}</p>
                        <div class="mb-2">\${tTags}</div>
                        \${w.examples && w.examples.length > 0 ? `<hr class="my-2"><ul class="ps-3 mb-0 list-unstyled">\${exList}</ul>` : ''}
                    </div>
                `;
                container.appendChild(card);
            });
        }

        function renderPagination(data) {
            const nav = document.getElementById('paginationNav');
            nav.innerHTML = '';
            
            if (!data || data.totalPages <= 1) return;

            // Previous button
            const prevLi = document.createElement('li');
            prevLi.className = 'page-item ' + (data.currentPage === 0 ? 'disabled' : '');
            prevLi.innerHTML = `<a class="page-link" href="#" onclick="runSearch(\${data.currentPage - 1}); return false;"><i class="bi bi-chevron-left"></i></a>`;
            nav.appendChild(prevLi);

            // Page numbers
            for (let i = 0; i < data.totalPages; i++) {
                const li = document.createElement('li');
                li.className = 'page-item ' + (i === data.currentPage ? 'active' : '');
                li.innerHTML = `<a class="page-link" href="#" onclick="runSearch(\${i}); return false;">\${i + 1}</a>`;
                nav.appendChild(li);
            }

            // Next button
            const nextLi = document.createElement('li');
            nextLi.className = 'page-item ' + (data.currentPage >= data.totalPages - 1 ? 'disabled' : '');
            nextLi.innerHTML = `<a class="page-link" href="#" onclick="runSearch(\${data.currentPage + 1}); return false;"><i class="bi bi-chevron-right"></i></a>`;
            nav.appendChild(nextLi);
        }

        function openAddWordModal() {
            document.getElementById('wordForm').reset();
            document.getElementById('wordId').value = '';
            document.getElementById('examplesContainer').innerHTML = '';
            
            // Show all topics and uncheck them
            const topicCbs = document.querySelectorAll('.topic-cb');
            topicCbs.forEach(cb => {
                cb.checked = false;
                const parent = cb.closest('.form-check');
                if (parent) parent.style.display = 'block';
            });
            
            document.getElementById('wordModalTitle').innerText = 'Thêm từ vựng';
            const modal = new bootstrap.Modal(document.getElementById('wordModal'));
            modal.show();
        }

        async function openEditWordModal(id) {
            try {
                const response = await fetch('/api/words/' + id);
                if (!response.ok) throw new Error('Không thể lấy thông tin từ vựng');
                const w = await response.json();
                
                document.getElementById('wordId').value = w.id;
                document.getElementById('wordText').value = w.text;
                document.getElementById('wordPOS').value = w.posKey || '';
                document.getElementById('wordDefinition').value = w.definition;
                
                // Handle checkbox selection for topics
                const topicCbs = document.querySelectorAll('.topic-cb');
                topicCbs.forEach(cb => {
                    const isChecked = (w.topics || []).some(t => t.id == cb.value);
                    cb.checked = isChecked;
                    
                    // Show all topics (reverting previous hide logic)
                    const parent = cb.closest('.form-check');
                    if (parent) {
                        parent.style.display = 'block';
                    }
                });
                
                // Examples
                const container = document.getElementById('examplesContainer');
                container.innerHTML = '';
                (w.examples || []).forEach(ex => addExampleRow(ex.sentence, ex.translation));

                document.getElementById('wordModalTitle').innerText = 'Sửa từ vựng';
                const modal = new bootstrap.Modal(document.getElementById('wordModal'));
                modal.show();
            } catch (err) {
                Swal.fire('Lỗi', 'Không thể lấy dữ liệu từ vựng: ' + err.message, 'error');
            }
        }

        function openManageTopicModal() {
            const modal = new bootstrap.Modal(document.getElementById('topicModal'));
            modal.show();
        }

        function addExampleRow(sentence = '', translation = '') {
            const div = document.createElement('div');
            div.className = 'example-item';
            div.innerHTML = '<button type="button" class="btn-remove-ex btn-sm btn" onclick="this.parentElement.remove()"><i class="bi bi-x-lg"></i></button>' +
                '<input type="text" class="form-control form-control-sm mb-1 ex-s" placeholder="Câu ví dụ..." value="' + sentence + '">' +
                '<input type="text" class="form-control form-control-sm ex-t" placeholder="Dịch..." value="' + translation + '">';
            document.getElementById('examplesContainer').appendChild(div);
        }

        function saveWord() {
            // Validate required fields
            var errors = [];
            if ($('#wordText').val().trim() === '') errors.push('Vui lòng nhập từ vựng.');
            if ($('#wordDefinition').val().trim() === '') errors.push('Vui lòng nhập nghĩa của từ.');

            if (errors.length > 0) {
                var list = '';
                $.each(errors, function(i, msg) { list += '<li>' + msg + '</li>'; });
                $('#validationErrors').html(list);
                $('#validationAlert').fadeIn();
                // Scroll to top of modal body
                $('.modal-body').animate({ scrollTop: 0 }, 300);
                return;
            }
            $('#validationAlert').hide();

            var data = {
                id: $('#wordId').val() || null,
                text: $('#wordText').val(),
                partOfSpeech: $('#wordPOS').val(),
                definition: $('#wordDefinition').val()
            };

            // Get topics (ManyToMany)
            var topics = [];
            $('.topic-cb:checked').each(function() {
                topics.push({ id: $(this).val() });
            });
            data['topics'] = topics;

            // Get examples (OneToMany)
            var examples = [];
            $('.example-item').each(function() {
                var s = $(this).find('.ex-s').val();
                var t = $(this).find('.ex-t').val();
                if (s || t) {
                    examples.push({ sentence: s, translation: t });
                }
            });
            data['examples'] = examples;

            $.ajax({
                type: 'POST',
                url: '/api/words',
                data: JSON.stringify(data),
                dataType: 'json',
                contentType: 'application/json',
                success: function (res) {
                    if (res.success) {
                        const modalEl = document.getElementById('wordModal');
                        const modal = bootstrap.Modal.getInstance(modalEl);
                        if (modal) modal.hide();
                        
                        Swal.fire({
                            title: 'Thành công',
                            text: 'Dữ liệu đã được lưu lại!',
                            icon: 'success',
                            confirmButtonColor: '#6366f1'
                        }).then(() => {
                            runSearch();
                        });
                    } else {
                        Swal.fire('Lỗi', res.message, 'error');
                    }
                },
                error: function (res) {
                    console.log('failed'); 
                    console.log(res);
                    Swal.fire('Lỗi', 'Không thể kết nối đến máy chủ', 'error');
                }
            });
        }

        // jQuery logic for selection and deletion
        $(document).ready(function() {
            // Check all functionality
            $('#checkAll').change(function() {
                $('.word-checkbox').prop('checked', $(this).prop('checked'));
            });

            // Handle Multiple Delete Button Click
            $('#btnDelete').click(function(e) {
                e.preventDefault();
                warningBeforeDelete();
            });

            // Handle Multiple Assign Topic Button Click
            $('#btnAssignTopic').click(function(e) {
                e.preventDefault();
                const selected = $('input[name="checkList"]:checked');
                if (selected.length === 0) {
                    Swal.fire('Chú ý', 'Vui lòng chọn ít nhất một mục!', 'info');
                    return;
                }
                const modal = new bootstrap.Modal(document.getElementById('bulkTopicModal'));
                modal.show();
            });

            // Handle Single Delete Button Click (using delegation for dynamic cards)
            $(document).on('click', '.btn-delete-word', function(e) {
                e.preventDefault();
                var id = $(this).data('id');
                deleteSingleWord(id);
            });
        });

        function showAlertBeforeDelete(callback) {
            Swal.fire({
                title: 'Xác nhận xóa?',
                text: "Dữ liệu đã xóa không thể khôi phục!",
                icon: 'warning',
                showCancelButton: true,
                confirmButtonColor: '#f43f5e',
                cancelButtonColor: '#64748b',
                confirmButtonText: 'Đồng ý xóa',
                cancelButtonText: 'Hủy'
            }).then((result) => {
                if (result.isConfirmed) {
                    callback();
                }
            });
        }

        function warningBeforeDelete() {
            var dataArray = $('input[name="checkList"]:checked').map(function () {
                return $(this).val();
            }).get();
            
            if (dataArray.length === 0) {
                Swal.fire('Chú ý', 'Vui lòng chọn ít nhất một mục để xóa!', 'info');
                return;
            }
            
            showAlertBeforeDelete(function () {
                deleteWordsAjax(dataArray);
            });
        }

        function deleteSingleWord(id) {
            showAlertBeforeDelete(function () {
                deleteWordsAjax([id]);
            });
        }

        function deleteWordsAjax(data) {
            $.ajax({
                url: '/api/words?ids=' + data.join(','),
                type: 'DELETE',
                success: function (res) {
                    Swal.fire({
                        title: 'Thành công',
                        text: res.message,
                        icon: 'success'
                    }).then(() => {
                        runSearch(); // Refresh list instead of full reload
                        $('#checkAll').prop('checked', false);
                    });
                },
                error: function (res) {
                    const msg = (res.responseJSON && res.responseJSON.message) ? res.responseJSON.message : 'Lỗi hệ thống';
                    Swal.fire('Lỗi', msg, 'error');
                }
            });
        }

        async function assignBulkTopic() {
            const topicId = document.getElementById('bulkTopicSelect').value;
            const wordIds = Array.from($('input[name="checkList"]:checked')).map(cb => cb.value);
            
            try {
                const res = await fetch('/api/words/bulk-topic?topicId=' + topicId + '&wordIds=' + wordIds.join(','), {
                    method: 'POST'
                });
                const data = await res.json();
                if (data.success) {
                    const modalEl = document.getElementById('bulkTopicModal');
                    const modal = bootstrap.Modal.getInstance(modalEl);
                    if (modal) modal.hide();
                    
                    Swal.fire('Thành công', data.message, 'success').then(() => {
                        runSearch();
                        $('#checkAll').prop('checked', false);
                    });
                } else {
                    Swal.fire('Lỗi', data.message, 'error');
                }
            } catch (err) {
                Swal.fire('Lỗi', 'Không thể gán chủ đề: ' + err.message, 'error');
            }
        }

        async function createTopic() {
            const name = document.getElementById('newTopicName').value;
            if (!name) return;
            try {
                const res = await fetch('/api/topics', { 
                    method: 'POST', 
                    headers: {'Content-Type': 'application/json'}, 
                    body: JSON.stringify({ name: name }) 
                });
                const data = await res.json();
                if (data.success) { 
                    location.reload(); 
                }
            } catch (err) { console.log('CreateTopic Error: ' + err.message); }
        }

        function openEditTopicModal(id, name) {
            document.getElementById('editTopicId').value = id;
            document.getElementById('editTopicName').value = name;
            const modal = new bootstrap.Modal(document.getElementById('editTopicModal'));
            modal.show();
        }

        async function updateTopic() {
            const id = document.getElementById('editTopicId').value;
            const name = document.getElementById('editTopicName').value;
            if (!name) return;

            try {
                const res = await fetch('/api/topics/' + id, {
                    method: 'PUT',
                    headers: {'Content-Type': 'application/json'},
                    body: JSON.stringify({ name: name })
                });
                const data = await res.json();
                if (data.success) {
                    Swal.fire('Thành công', 'Đã cập nhật tên chủ đề', 'success').then(() => location.reload());
                } else {
                    Swal.fire('Lỗi', data.message, 'error');
                }
            } catch (err) {
                Swal.fire('Lỗi', 'Không thể cập nhật: ' + err.message, 'error');
            }
        }

        async function deleteTopic(id) {
            if (!id) return;
            // Use Swal for topic delete too for consistency
            showAlertBeforeDelete(function() {
                $.ajax({
                    url: '/api/topics/' + id,
                    type: 'DELETE',
                    success: function(res) {
                        Swal.fire('Thành công', res.message, 'success').then(() => location.reload());
                    },
                    error: function(res) {
                        const msg = (res.responseJSON && res.responseJSON.message) ? res.responseJSON.message : 'Vẫn còn từ vựng bên trong';
                        Swal.fire('Lỗi', msg, 'error');
                    }
                });
            });
        }

        /* New Functions for Detail View & Voice */
        function handleCardClick(event, id) {
            // Check if user clicked something that shouldn't open the modal
            if (event.target.closest('.word-checkbox') || 
                event.target.closest('.dropdown') || 
                event.target.closest('.btn-speak-mini')) {
                return;
            }
            openDetailModal(id);
        }

        async function openDetailModal(id) {
            try {
                const response = await fetch('/api/words/' + id);
                if (!response.ok) throw new Error('Không thể tải chi tiết');
                const w = await response.json();
                
                document.getElementById('detailWordText').innerText = w.text;
                document.getElementById('detailWordPOS').innerText = w.partOfSpeech || '';
                document.getElementById('detailDefinition').innerText = w.definition;
                
                // Examples
                const container = document.getElementById('detailExamplesContainer');
                container.innerHTML = '';
                if (w.examples && w.examples.length > 0) {
                    document.getElementById('detailExamplesSection').style.display = 'block';
                    w.examples.forEach(ex => {
                        const div = document.createElement('div');
                        div.className = 'detail-example-item';
                        div.innerHTML = `
                            <div class="detail-example-sentence">\${ex.sentence}</div>
                            <div class="detail-example-translation">\${ex.translation}</div>
                        `;
                        container.appendChild(div);
                    });
                } else {
                    document.getElementById('detailExamplesSection').style.display = 'none';
                }
                
                const modal = new bootstrap.Modal(document.getElementById('detailModal'));
                modal.show();
            } catch (err) {
                Swal.fire('Lỗi', err.message, 'error');
            }
        }

        function speak(text) {
            if ('speechSynthesis' in window) {
                window.speechSynthesis.cancel();
                const utter = new SpeechSynthesisUtterance(text);
                utter.lang = 'en-US';
                utter.rate = 0.9;
                utter.volume = 1.0; // Set volume to maximum (1.0)
                utter.pitch = 1.0;
                window.speechSynthesis.speak(utter);
            }
        }

        function speakFromDetail() {
            const text = document.getElementById('detailWordText').innerText;
            speak(text);
        }
    </script>
</body>
</html>
