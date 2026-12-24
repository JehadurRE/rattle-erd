CREATE TABLE shipments (warehouse_id int NOT NULL, shipment_no int NOT NULL, PRIMARY KEY (warehouse_id, shipment_no));
CREATE TABLE shipment_lines (
  id bigint PRIMARY KEY,
  warehouse_id int NOT NULL,
  shipment_no int NOT NULL,
  FOREIGN KEY (warehouse_id, shipment_no) REFERENCES shipments(warehouse_id, shipment_no)
);
