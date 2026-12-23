
-- Name: Prarthna Kesharwani
-- Roll Number: 10993
-- Unit Number: 5
-- Question Number: Q5.2
-- Practical Title: Audit Trail Trigger and Role-Based Access Control
-- Database: PostgreSQL

CREATE TABLE IF NOT EXISTS Product_aud (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) CHECK (price >= 0),
    stock INT CHECK (stock >= 0)
);

CREATE TABLE IF NOT EXISTS Product_Audit_aud (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT,
    operation_type VARCHAR(10),
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    old_stock INT,
    new_stock INT,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    changed_by VARCHAR(50) DEFAULT 'system'
);

INSERT IGNORE INTO Product_aud VALUES
(1, 'Keyboard', 800, 20),
(2, 'Mouse', 400, 30);

DELIMITER //

-- Trigger for UPDATE
CREATE TRIGGER product_audit_update
AFTER UPDATE ON Product_aud
FOR EACH ROW
BEGIN
    INSERT INTO Product_Audit_aud (
        product_id, operation_type,
        old_price, new_price,
        old_stock, new_stock,
        changed_by
    )
    VALUES (
        OLD.product_id, 'UPDATE',
        OLD.price, NEW.price,
        OLD.stock, NEW.stock,
        'system'
    );
END //

-- Trigger for DELETE
CREATE TRIGGER product_audit_delete
AFTER DELETE ON Product_aud
FOR EACH ROW
BEGIN
    INSERT INTO Product_Audit_aud (
        product_id, operation_type,
        old_price, new_price,
        old_stock, new_stock,
        changed_by
    )
    VALUES (
        OLD.product_id, 'DELETE',
        OLD.price, NULL,
        OLD.stock, NULL,
        'system'
    );
END //

DELIMITER ;

-- Test UPDATE
UPDATE Product_aud
SET price = 850, stock = 18
WHERE product_id = 1;

-- Test DELETE
DELETE FROM Product_aud
WHERE product_id = 2;

-- Display audit history
SELECT * FROM Product_Audit_aud
ORDER BY audit_id;

-- Display remaining products
SELECT * FROM Product_aud;