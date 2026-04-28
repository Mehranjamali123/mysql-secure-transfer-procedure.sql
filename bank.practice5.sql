CREATE DATABASE IF NOT EXISTS bank_practice5;
USE bank_practice5;

CREATE TABLE accounts (
    account_id INT PRIMARY KEY,
    customer_name VARCHAR(50),
    balance DECIMAL(10,2)
);

CREATE TABLE transaction_log (
    txn_id INT AUTO_INCREMENT PRIMARY KEY,
    from_account INT,
    to_account INT,
    amount DECIMAL(10,2),
    fee DECIMAL(10,2),
    status VARCHAR(20),
    message VARCHAR(100),
    txn_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO accounts VALUES
(101, 'Ali', 10000),
(102, 'Ahmed', 5000),
(103, 'Sara', 8000);

DELIMITER $$ 

CREATE PROCEDURE transfer_secure (
IN p_from INT,
IN p_to INT,
IN p_amount DECIMAL(10,2)
)
BEGIN
DECLEAR v_balance DECIMAL(10,2);
DECLEAR v_receive INT,
DECLEAR v_total_today DECIMAL(10,2),
DECLEAR v_fee DECIMAL(10,2);

  -- Error handler
  DECLEAR EXIST HANDLER SQLEXCEPTION;
  
  BEGIN 
  ROLLBACK;
  INSERT INTO transaction_log(from_account, to_account, amount, fee, status, message)
  VALUES (p_from, p_to, p_amount, 0, 'failed', 'system error');
  END;
  
  START TRANSACTION;
  
  -- Lock sender row (prevent concurrency issues)
  SELECT balance INTO v_balance FROM accounts
  WHERE account_id = p_from FOR UPDATE;
  
   -- Check receiver exists
   SELECT COUNT(*) INTO v_receiver FROM account
   WHERE account_id = p_to;
   
   -- Calculate today's total transfer
   SELECT IFNULL(SUM(amount),0) INTO v_total_today FROM transaction_log
   WHERE from_account = p_from
   AND DATE(txn_date) = CURDATE()
   AND status = 'success';
   
       -- Calculate fee (2%)
SET v_fee = p_amount * 0.02;

-- Validation
IF p_from = p_to THEN
INSERT INTO transaction_log VALUES (NULL, p_from, p_to, p_amount, 0, 'failed',
'same account', NOW());
ROLLBACK;

ELSEIF v_receiver = 0 THEN\
INSERT INTO  transaction_log VALUES (NULL, p_from, p_to, p-amount, 0, 'failed',
'receiver not found',NOW());
ROLLBACK;

ELSEIF v_balance < (p_amount + v_free) THEN
INSERT INTO transaction_log VALUES 
        (NULL, p_from, p_to, p_amount, v_fee, 'FAILED', 'Insufficient balance', NOW());
        ROLLBACK;
        
ELSEIF (v_total_today + p_amount) > 5000 THEN

        INSERT INTO transaction_log VALUES 
        (NULL, p_from, p_to, p_amount, v_fee, 'FAILED', 'Daily limit exceeded', NOW());
        ROLLBACK;
        
ELSE

 -- Deduct with fee
 UPDATE accounts SET balance = balance - (p_amount - v_fee)
 WHERE account_id = p_from;
 
 -- Add to receiver
 UPDATE accounts SET balance =  balance + p_amount
 WHERE account_id = p_to;
 
 -- Log success
 INSERT INTO transaction_log 
        (from_account, to_account, amount, fee, status, message)
        VALUES (p_from, p_to, p_amount, v_fee, 'SUCCESS', 'Transfer OK');

        COMMIT;

    END IF;

END $$

DELIMITER ;
 
 CALL transfer_secure(101, 102, 1000);
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 











