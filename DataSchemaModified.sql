CREATE TABLE tbl_user_accounts (
	account_id INTEGER PRIMARY KEY,
    full_name varchar(120) NOT NULL,
    email VARCHAR(120) NOT  NULL UNIQUE
);
