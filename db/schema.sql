# Arbitrage Pipeline Schema Architecture v1

CREATE DATABASE IF NOT EXISTS price_arbitrage;
USE price_arbitrage;
	
CREATE TABLE IF NOT EXISTS sources(
	id INT PRIMARY KEY AUTO_INCREMENT,
	name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS products(
	id INT PRIMARY KEY AUTO_INCREMENT,
	title VARCHAR(300) UNIQUE NOT NULL,
	is_matched ENUM('matched','unmatched','partial') DEFAULT 'unmatched' NOT NULL
	# (DEFAULT + NOT NULL) mitigates NULL ingestion
);

CREATE TABLE IF NOT EXISTS product_listings(
	id INT PRIMARY KEY AUTO_INCREMENT,
	product_id INT, # NULL until matching runs
	source_id INT NOT NULL,
	listing TEXT NOT NULL,
	brand VARCHAR (60),
	website_pid VARCHAR(60),
	url VARCHAR(500) UNIQUE,
	image JSON,
	UNIQUE KEY uq_source_pid (source_id, website_pid), # dedup within a source
	FOREIGN KEY (product_id) REFERENCES products(id),
	FOREIGN KEY (source_id) REFERENCES sources(id)
);

CREATE TABLE IF NOT EXISTS price_scraped(
	id INT PRIMARY KEY AUTO_INCREMENT,
	product_listings_id INT NOT NULL,
	price_usd DECIMAL(10,2) NOT NULL,
	scraped_at DATETIME NOT NULL,
	FOREIGN KEY (product_listings_id) REFERENCES product_listings(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS load_errors(
	id INT PRIMARY KEY AUTO_INCREMENT,
	source VARCHAR(100),
	stage ENUM('validate','insert') NOT NULL,
	payload JSON NOT NULL,
	error TEXT NOT NULL,
	created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE, IS_NULLABLE, COLUMN_DEFAULT
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'price_arbitrage'
ORDER BY TABLE_NAME, ORDINAL_POSITION;
