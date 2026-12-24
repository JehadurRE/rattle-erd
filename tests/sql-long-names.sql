CREATE TABLE international_customer_account_billing_addresses (
  international_customer_account_id bigint PRIMARY KEY,
  a_very_long_column_name_for_the_street_address_line_one varchar(255) NOT NULL,
  another_extremely_long_column_name_here_too varchar(255)
);
