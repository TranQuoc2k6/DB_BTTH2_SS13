create database btth2_ss13;
use btth2_ss13;

create table products (
	product_code int primary key auto_increment,
    product_name varchar(100) not null,
    stock int not null
);

create table order_items (
	order_id int primary key auto_increment,
    product_code int not null,
    foreign key (product_code) references products(product_code),
    order_date timestamp,
    quantity int not null
);

create table inventory_log (
	log_id int primary key auto_increment,
    product_code int not null,
	foreign key (product_code) references products(product_code),
	old_qty int,
    new_qty int,
    change_date timestamp,
    note text
);

INSERT INTO products (product_name, stock) VALUES 
('Laptop Dell XPS', 50),
('iPhone 15 Pro', 30),
('Samsung S24 Ultra', 25),
('Bàn phím cơ AKKO', 100),
('Chuột Logitech G502', 80);

INSERT INTO order_items (product_code, order_date, quantity) VALUES 
(1, '2024-05-10 08:30:00', 2),
(2, '2024-05-10 09:15:00', 1),
(3, '2024-05-11 14:00:00', 1),
(4, '2024-05-12 10:45:00', 5),
(5, '2024-05-13 16:20:00', 3);

INSERT INTO inventory_log (product_code, old_qty, new_qty, change_date, note) VALUES 
(1, 52, 50, '2024-05-10 08:35:00', 'Xuất kho cho đơn hàng #1'),
(2, 31, 30, '2024-05-10 09:20:00', 'Xuất kho cho đơn hàng #2'),
(3, 26, 25, '2024-05-11 14:05:00', 'Xuất kho cho đơn hàng #3'),
(4, 105, 100, '2024-05-12 10:50:00', 'Xuất kho cho đơn hàng #4'),
(5, 83, 80, '2024-05-13 16:25:00', 'Xuất kho cho đơn hàng #5');

-- cập nhật tự động
drop trigger if exists tg_after_insert_order_items;
delimiter //
create trigger tg_after_insert_order_items
	after insert on order_items
    for each row
begin
    declare new_stock int;
    declare old_stock int;
    
    select stock into old_stock
    from products
    where product_code = new.product_code;
    
	update products
    set stock = stock - new.quantity
    where product_code = new.product_code;
    
	select stock into new_stock
    from products
    where product_code = new.product_code;
    
	insert into inventory_log (product_code, old_qty, new_qty, change_date, note)
    values
		(new.product_code, old_stock, new_stock, new.order_date, 'Bán hàng - Đơn mới');
end;
// delimiter ;

insert into order_items (product_code, order_date, quantity) 
values 
	(2, '2024-05-10 09:15:00', 1);
    
select * from products;
select * from inventory_log;


-- cập nhật thủ công
drop trigger if exists tg_after_update_product;
delimiter //
create trigger tg_after_update_product
	after update on products 
    for each row
begin
	if old.stock <> new.stock then
		insert into inventory_log (product_code, old_qty, new_qty, note)
		values
			(new.product_code, old.stock, new.stock, 'Cập nhật kho thủ công!');
	end if;
end;
// delimiter ;

update products
set stock = stock - 1
where product_code = 4;

select * from inventory_log;
