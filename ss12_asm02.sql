-- bảng sản phẩm
create table products (
    product_id serial primary key,
    name varchar(50),
    stock int
);

-- bảng bán hàng
create table sales (
    sale_id serial primary key,
    product_id int references products(product_id),
    quantity int
);

-- function kiểm tra tồn kho
create or replace function check_stock()
returns trigger
as $$
declare
    v_stock int;
begin
    select stock
    into v_stock
    from products
    where product_id = new.product_id;

    if new.quantity > v_stock then
        raise exception 'khong du hang trong kho';
    end if;

    return new;
end;
$$ language plpgsql;

-- trigger kiểm tra trước khi insert
create trigger trg_check_stock
before insert
on sales
for each row
execute function check_stock();

-- dữ liệu mẫu
insert into products(name, stock)
values
('ban phim', 10),
('chuot', 20),
('man hinh', 5);

-- hợp lệ
insert into sales(product_id, quantity)
values (1, 3);

-- lỗi vì vượt tồn kho
insert into sales(product_id, quantity)
values (3, 10);

-- kiểm tra dữ liệu
select * from products;
select * from sales;