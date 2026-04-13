Project Progress: Vocabulary Flashcard System
Tiến độ tổng quan: 85% (Đã xây dựng View & Flashcard Logic) Cơ sở dữ liệu: MySQL

Dưới đây là Checklist chi tiết quá trình thực hiện dự án. File này sẽ được cập nhật liên tục (chuyển [ ] thành [x]) cùng tiến độ %.

Giai đoạn 1: Init Project & Database MySQL (100%)
[x] Tải/Tạo Spring Boot Project (JPA, Web, MySQL, JSP).
[x] Cấu hình chuỗi kết nối MySQL tại application.properties.
[x] Thiết lập cấu trúc Package chuẩn (controller, service, repository, entity, dto, enums).
Giai đoạn 2: Phát triển Tầng Data (Entities & Repositories) (100%)
[x] Enums: Tạo RelationType (SYNONYM, ANTONYM, RELATED).
[x] Entities:
[x] Word (id, text, part_of_speech, image_url, definition)
[x] Example (id, sentence, translation, word_id)
[x] Topic (id, name, description)
[x] WordRelation (id, word1, word2, relationType)
[x] UserProgress (id, word_id, user_id, box_level, next_review_date)
[x] Mapping Cấu trúc ERD: ManyToMany (Word-Topic), ManyToOne, OneToMany chuẩn xác.
[x] Repositories: Tạo interface. Fix lỗi N+1 Query bằng @EntityGraph hoặc JOIN FETCH.
[x] Custom Queries: Viết JPQL tìm Synonym 2 chiều, lấy từ vựng theo Topics và tới hạn ôn tập (next_review_date <= NOW()).
Giai đoạn 3: Phát triển Tầng Business Logic (Service Layer) (100%)
[x] Thêm / sửa từ vựng với hình ảnh minh họa (WordService).
[x] Liên kết từ vựng vào nhiều Topics (TopicService).
[x] Thiết lập quan hệ từ (Synonym / Antonym) không trùng lặp (WordRelationService).
[x] Tính toán logic Spaced Repetition (Phân loại Box & Ngày ôn tiếp theo).
Giai đoạn 4: Giao diện Front-end (JSP & Bootstrap 5 & JS) (80%)
[x] UI Layout Core: Áp dụng chuẩn ui-ux-pro-max, Glassmorphism, Floating Navbars. Tránh dùng emoji, sử dụng SVG icons (Heroicons).
[x] Word List View: Trang quản lý từ vựng (Filters, Search, Topic Filter).
[x] Flashcard Mode:
[x] Xây dựng Component thẻ Card có chức năng Flip (Lật bài) bằng CSS transform: rotateY.
[x] Tích hợp Web Speech API Javascript cho tính năng phát âm tại trình duyệt khi click icon thẻ.
[ ] Update tiến độ On-click qua AJAX (Learn/Need Review) để đổi box_level.
[ ] Responsive Mobile: Kiểm thử lưới Bootstrap UI trên màn hình điện thoại (Mobile-first).
Giai đoạn 5: Tối ưu, Mở Rộng & Bàn Giao (0%)
[ ] Khắc phục các Warning trong Log, kiểm thử lỗi N+1 Console.
[ ] Tích hợp tự động Free Dictionary API (Bổ trợ nếu cần lấy ảnh/nghĩa nhanh).
[ ] Rà soát Clean Code và Security (Phòng chống SQL Injection).
