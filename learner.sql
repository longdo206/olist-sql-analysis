--drop table test_table;
--commit;
SELECT
    'customers' AS bang,
    COUNT(*)    AS so_dong
FROM  
    olist_customers_dataset
UNION ALL
SELECT
    'orders',
    COUNT(*)
FROM
    olist_orders_dataset
UNION ALL
SELECT
    'order_items',
    COUNT(*)
FROM
    olist_order_items_dataset
UNION ALL
SELECT
    'payments',
    COUNT(*)
FROM
    olist_order_payments_dataset
UNION ALL
SELECT
    'products',
    COUNT(*)
FROM
    olist_products_dataset
UNION ALL
SELECT
    'sellers',
    COUNT(*)
FROM
    olist_sellers_dataset;
    desc olist_orders_dataset;

--truncate table olist_customers_dataset;
--drop table olist_customers_dataset;



SELECT
    c.customer_unique_id,
    o.order_id,
    o.order_purchase_timestamp,
    ROW_NUMBER()
    OVER(PARTITION BY c.customer_unique_id
         ORDER BY
             o.order_purchase_timestamp
    ) AS thu_tu_don
FROM
         olist_orders_dataset o
    JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
--fetch first 50 rows only;
--where thu_tu_don = 2
;

--    with don_hang as (
SELECT
    c.customer_unique_id,
    o.order_id,
    o.order_purchase_timestamp,
    ROW_NUMBER()
    OVER(
--           partition by c.customer_unique_id
        ORDER BY
            o.order_purchase_timestamp DESC
--           ) as thu_tu_don
    ) AS thu_tu_gan_nhat
FROM
         olist_orders_dataset o
    JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
--    )
    select * from don_hang where thu_tu_gan_nhat = 1;
--    select count(*) from don_hang where thu_tu_gan_nhat = 1;
--    select round( 100.0 * count(case when thu_tu_don = 2 then 1 end) / count(distinct customer_unique_id), 2) as rate from don_hang;   

with doanh_thu_thang as (
select trunc(o.order_purchase_timestamp, 'MM') as thang,
sum(p.payment_value) as doanh_thu
from olist_orders_dataset o 
join olist_order_payments_dataset p on o.order_id = p.order_id
where o.order_status = 'delivered'
and o.order_purchase_timestamp >= date '2017-01-01'
group by trunc(o.order_purchase_timestamp, 'MM')
)
--select thang, 
--doanh_thu, 
--sum(doanh_thu) over (order by thang) as doanh_thu_luy_ke

--select sum(doanh_thu)
--from doanh_thu_thang order by thang;

select thang,
doanh_thu,
lag(doanh_thu) over (order by thang) as doanh_thu_thang_truoc,
round((doanh_thu - lag(doanh_thu) over (order by thang)) / lag(doanh_thu) over (order by thang) * 100, 1) as tang_truong_pct
from doanh_thu_thang;

select p.* 
from olist_orders_dataset o 
join olist_order_payments_dataset p on o.order_id = p.order_id
where o.order_status = 'delivered'
and payment_type in ('voucher')
and o.order_purchase_timestamp >= date '2017-11-01'
and o.order_purchase_timestamp <= date '2017-11-30'
;

select trunc(o.order_purchase_timestamp, 'MM') as thang, //kiem tra ti le su dung voucher theo thang
       round (100 * sum(case when p.payment_type = 'voucher' then p.payment_value end) / sum(p.payment_value) , 1) as voucher_pct
from olist_orders_dataset o
join olist_order_payments_dataset p on o.order_id = p.order_id
where o.order_status = 'delivered'
and o.order_purchase_timestamp >= date '2017-01-01'
group by trunc (o.order_purchase_timestamp, 'MM')
order by thang;

//kiem tra gia tri moi don
select trunc(o.order_purchase_timestamp, 'MM') as thang,
count(distinct o.order_id) as so_don,
round(sum(p.payment_value) / count(distinct o.order_id), 2) as gia_tri_don_tb
from olist_orders_dataset o
join olist_order_payments_dataset p on o.order_id = p.order_id
where o.order_status = 'delivered'
and o.order_purchase_timestamp >= date '2017-01-01'
group by trunc(o.order_purchase_timestamp, 'MM')
order by thang;

select trunc(o.order_purchase_timestamp, 'DD') as ngay,
count(distinct o.order_id) as so_don
from olist_orders_dataset o
join olist_order_payments_dataset p on o.order_id = p.order_id
where o.order_status = 'delivered'
and o.order_purchase_timestamp >= date '2017-11-15'
and o.order_purchase_timestamp <= date '2017-11-30'
group by trunc(o.order_purchase_timestamp, 'DD')
order by ngay;

--select trunc(order_purchase_timestamp) as ngay,
--       count(*) as so_don
--from olist_orders_dataset
--where order_status = 'delivered'
--  and order_purchase_timestamp >= date '2017-11-15'
--  and order_purchase_timestamp <  date '2017-12-01'
--group by trunc(order_purchase_timestamp)
--order by ngay;

--with xep_hang as (
--select o.seller_id as nguoi_ban,
--sum(o.price) as doanh_thu
--from olist_order_items_dataset o
--join olist_orders_dataset p on o.order_id = p.order_id
--where p.order_status = 'delivered'
--group by o.seller_id
--
--)
--select nguoi_ban, doanh_thu,
--rank() over (order by doanh_thu desc) as hang
--from xep_hang
--where hang <= 10
--order by hang
--FETCH FIRST 10 ROWS ONLY
--;

with doanh_thu_nguoi_ban as (
select oi.seller_id as nguoi_ban,
sum(oi.price) as doanh_thu
from olist_order_items_dataset oi
join olist_orders_dataset o on oi.order_id = o.order_id
where o.order_status = 'delivered'
group by oi.seller_id
),
xep_hang as (
select nguoi_ban,
doanh_thu,
rank() over (order by doanh_thu desc) as hang
from doanh_thu_nguoi_ban
)
select * from xep_hang where hang <= 10 order by hang;

with so_don as (
select oi.seller_id as nguoi_ban,
count(distinct oi.order_id) as so_don_hang
from olist_order_items_dataset oi
join olist_orders_dataset o on oi.order_id = o.order_id
where o.order_status = 'delivered'
group by oi.seller_id
),
xep_hang as (
select nguoi_ban,
so_don_hang,
rank() over (order by so_don_hang desc) as hang_1,
dense_rank() over (order by so_don_hang desc) as hang_2,
row_number() over (order by so_don_hang desc) as hang_3
from so_don
)
select * from xep_hang where so_don_hang =3 order by so_don_hang desc;

with doanh_thu_nguoi_ban as (
select oi.seller_id as nguoi_ban,
sum(oi.price) as doanh_thu,
s.seller_state as bang
from olist_order_items_dataset oi
join olist_sellers_dataset s on oi.seller_id = s.seller_id
join olist_orders_dataset o on oi.order_id = o.order_id
where o.order_status = 'delivered'
group by oi.seller_id, s.seller_state
),
xep_hang as (
select nguoi_ban,
doanh_thu,
bang,
rank() over (partition by bang order by doanh_thu desc) as hang,
--row_number() over (partition by bang order by doanh_thu desc) as hang
sum(doanh_thu) over (partition by bang) as tong_doanh_thu_bang,
count (*) over (partition by bang) as so_nguoi_ban
from doanh_thu_nguoi_ban
)
--select * from xep_hang where hang = 1 order by doanh_thu
--select nguoi_ban,
--bang,
--doanh_thu,
--tong_doanh_thu_bang,
--so_nguoi_ban,
--round(100 * doanh_thu / tong_doanh_thu_bang, 1) as ty_trong_pct
--from xep_hang
--where hang = 1
--order by ty_trong_pct desc;

select bang, count(*) as so_nguoi_ban
from doanh_thu_nguoi_ban
group by bang
order by so_nguoi_ban desc;








 