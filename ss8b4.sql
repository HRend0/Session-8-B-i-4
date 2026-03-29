create schema ss8b4;
create table ss8b4.products (
id serial primary key,
name varchar(100),
price numeric,
discount_percent int
);

insert into ss8b4.products (name, price, discount_percent) values
('tai nghe bluetooth', 1000000, 10),
('loa thông minh', 2000000, 60),
('sạc dự phòng', 500000, 20);

create or replace procedure ss8b4.calculate_discount(
p_id int, 
out p_final_price numeric
)
language plpgsql
as $$
declare
v_price numeric;
v_discount int;
begin
select price, discount_percent 
into v_price, v_discount
from ss8b4.products
where id = p_id;
if v_price is null then
raise exception 'sản phẩm mã % không tồn tại', p_id;
end if;
if v_discount > 50 then
v_discount := 50;
end if;
p_final_price := v_price - (v_price * v_discount / 100);
update ss8b4.products
set price = p_final_price
where id = p_id;
end;
$$;
do $$
declare
v_result_price numeric;
begin
call ss8b4.calculate_discount(2, v_result_price);
raise notice 'giá sau khi áp dụng giảm giá (tối đa 50%%) của sản phẩm 2 là: %', v_result_price;
end $$;
select * from ss8b4.products where id = 2;