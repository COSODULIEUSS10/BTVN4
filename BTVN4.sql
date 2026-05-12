
-- =============================================================================
-- PHẦN 1: THIẾT KẾ BẢNG (REQUIREMENT 1)
-- =============================================================================

DROP TABLE IF EXISTS Pharmacy_Inventory;

CREATE TABLE Pharmacy_Inventory (
    Inventory_ID INT AUTO_INCREMENT PRIMARY KEY,
    Drug_Name VARCHAR(255),
    Batch_Number VARCHAR(50),
    Expiry_Date DATE,
    Quantity INT
);

-- =============================================================================
-- PHẦN 2: TRIỂN KHAI VÀ SO SÁNH INDEX (REQUIREMENT 2)
-- =============================================================================

/* SO SÁNH HIỆU NĂNG:
   
   1. Giải pháp 2 Index đơn lẻ (Drug_Name) và (Expiry_Date):
      - Khi truy vấn dùng cả 2 điều kiện (AND), Database Engine thường chỉ chọn được 
        MỘT Index tốt nhất để sử dụng, sau đó phải quét thủ công tập kết quả còn lại.
      - Hiệu năng không đạt tối ưu khi bảng có hàng triệu dòng.

   2. Giải pháp 1 Composite Index (Drug_Name, Expiry_Date):
      - Đây là giải pháp tối ưu nhất cho bài toán này. 
      - Index được sắp xếp theo cụm: Tìm đúng tên thuốc TRƯỚC, sau đó dữ liệu về 
        Hạn sử dụng đã được sắp xếp sẵn ngay bên trong nhóm đó.
      - Giúp Database tìm ra chính xác các lô thuốc sắp hết hạn chỉ trong 1 lần quét chỉ mục.
*/

-- Triển khai Composite Index
CREATE INDEX idx_drug_expiry ON Pharmacy_Inventory(Drug_Name, Expiry_Date);

-- =============================================================================
-- PHẦN 3: PHÂN TÍCH KỸ THUẬT VỚI EXPLAIN (REQUIREMENT 3)
-- =============================================================================

-- 3.1. Kiểm tra hiệu quả của Composite Index
EXPLAIN SELECT * FROM Pharmacy_Inventory 
WHERE Drug_Name = 'Paracetamol' AND Expiry_Date < '2026-12-31';

/* KẾT QUẢ PHÂN TÍCH:
   - key: idx_drug_expiry (Xác nhận đã sử dụng Composite Index).
   - type: range (Truy vấn trong khoảng giá trị, rất nhanh).
*/

-- 3.2. Giải thích hiện tượng Index bị "vô hiệu hóa" với LIKE '%keyword%'
/* VẤN ĐỀ: Khi dùng LIKE với dấu % ở đầu (Wildcard ở bên trái):
   - Cơ chế Index B-Tree sắp xếp dữ liệu từ trái sang phải. 
   - Nếu không biết ký tự bắt đầu là gì, Database không thể nhảy đến vị trí cụ thể trong Index.
   - Hậu quả: Database buộc phải thực hiện Full Table Scan (quét toàn bộ 2 triệu dòng), 
     làm vô hiệu hóa hoàn toàn Index đã đánh.
*/

-- Câu lệnh gây chậm hệ thống:
EXPLAIN SELECT * FROM Pharmacy_Inventory WHERE Drug_Name LIKE '%Sora%';

-- 3.3. Giải pháp khắc phục để tối ưu tìm kiếm theo tên
/* GIẢI PHÁP 1: Tối ưu lại cấu trúc LIKE (Chỉ để % ở cuối)
   - Nếu nghiệp vụ cho phép tìm kiếm theo kiểu "Bắt đầu bằng...", hãy dùng: LIKE 'keyword%'
   - Lúc này Index vẫn hoạt động vì Database xác định được các ký tự đầu tiên.

   GIẢI PHÁP 2: Sử dụng Full-text Search (FTS)
   - Đánh Index loại FULLTEXT cho cột Drug_Name.
   - Sử dụng hàm MATCH...AGAINST để tìm kiếm từ khóa. Đây là cách tối ưu nhất 
     để tìm kiếm chuỗi trong các tập dữ liệu lớn.
*/

-- Minh họa giải pháp Full-text Search:
-- CREATE FULLTEXT INDEX idx_drug_name_fts ON Pharmacy_Inventory(Drug_Name);
-- SELECT * FROM Pharmacy_Inventory WHERE MATCH(Drug_Name) AGAINST('Sora');
