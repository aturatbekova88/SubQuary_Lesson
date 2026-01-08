create type device_type as enum('PHONE', 'TABLET', 'LAPTOP', 'DESKTOP');

create type category_type as enum ('Electronics', 'HomeAppliance', 'Gaming', 'Other');

create table devices(
                        id serial primary key,
                        product_name varchar not null,
                        product_company varchar not null,
                        price numeric not null,
                        device_type device_type,
                        category_type category_type
);

create table customers(
                          id serial primary key,
                          name varchar not null
);

create table cheques(
                        id serial primary key,
                        device_id int references devices(id),
                        customer_id int references customers(id),
                        price numeric not null,
                        date_of_purchase date not null
);

INSERT INTO devices (product_name, product_company, price, device_type, category_type)
VALUES ('iPhone 14', 'Apple', 1200, 'PHONE', 'Electronics'),
       ('MacBook Pro', 'Apple', 2500, 'LAPTOP', 'Electronics'),
       ('iPad', 'Apple', 1100, 'TABLET', 'Electronics'),
       ('Galaxy S23', 'Samsung', 1000, 'PHONE', 'Electronics'),
       ('Galaxy Tab', 'Samsung', 800, 'TABLET', 'Electronics'),
       ('ThinkPad X1', 'Lenovo', 1500, 'LAPTOP', 'Electronics'),
       ('Yoga 7', 'Lenovo', 1200, 'LAPTOP', 'Electronics'),
       ('Surface Pro', 'Microsoft', 1300, 'TABLET', 'Electronics'),
       ('Surface Laptop', 'Microsoft', 2000, 'LAPTOP', 'Electronics'),
       ('Pixel 7', 'Google', 900, 'PHONE', 'Electronics'),
       ('Pixelbook', 'Google', 1800, 'TABLET', 'Electronics'),
       ('Alienware', 'Dell', 3000, 'DESKTOP', 'Electronics');

INSERT INTO customers (name)
VALUES ('Alice'),
       ('Bob'),
       ('Charlie'),
       ('Diana'),
       ('Eve');

INSERT INTO cheques (device_id, customer_id, price, date_of_purchase)
VALUES (1, 1, 1200, '2025-12-01'),
       (2, 1, 2500, '2025-12-02'),
       (5, 1, 800,  '2025-12-03'),
       (3, 1, 1000, '2025-12-09'),
       (3, 2, 1000, '2025-12-01'),
       (4, 2, 800,  '2025-12-04'),
       (1, 2, 1200, '2025-12-05'),
       (3, 2, 1000, '2025-12-10'),
       (6, 3, 1500, '2025-12-01'),
       (7, 3, 1200, '2025-12-06'),
       (9, 3, 2000, '2025-12-07'),
       (3, 3, 1000, '2025-12-11'),
       (8, 4, 1300, '2025-12-01'),
       (10, 4, 1800, '2025-12-08'),
       (3, 4, 1000, '2025-12-12'),
       (3, 5, 1000, '2025-12-03'),
       (5, 5, 800,  '2025-12-04'),
       (11, 5, 1800, '2025-12-05'),
       (3, 5, 1000, '2025-12-13');

--1. Получить имена клиентов, которые покупали устройства дороже средней цены всех устройств
select c.name from customers c
                       join cheques ch on ch.customer_id = c.id where ch.price > (select avg(price) from devices);
--2. Получить список компаний, чьи устройства никогда не покупались
select d.product_company from devices d
                                  left join cheques ch on ch.device_id = d.id where ch.id  is null;
--3. Найти устройства, которые покупались больше одного раза
select d.product_name from devices d
                               join cheques ch on ch.device_id = d.id group by d.product_name having count(*) > 1;
--4. Вывести клиентов, купивших самое дорогое устройство
select c.name from customers c
                       join cheques ch on ch.customer_id = c.id
                       join devices d on ch.device_id = d.id where d.price = (select max(price) from devices);
--5. Найти клиентов, которые купили хотя бы одно устройство от компании "Apple"
select distinct c.name from customers c
                                join cheques ch on ch.customer_id = c.id
                                join devices d on ch.device_id = d.id where d.product_company = 'Apple';
--6. Вывести клиентов, которые не купили ни одного устройства, стоящего меньше 500
select distinct c.name from customers c
                                left join cheques ch on c.id = ch.customer_id
                                left join devices d on ch.device_id = d.id and d.price < 500 where d.id is null;
--7. Вывести клиентов, чья общая сумма покупок больше, чем средняя сумма всех клиентов
select c.name from customers c
                       join cheques ch on c.id = ch.customer_id group by c.id, c.name
having sum(ch.price) > (select avg(s) from (select sum(che.price) as s from cheques che
                                            group by che.customer_id) as t);
--8. Получить название самого часто покупаемого устройства
select d.product_name from devices d
                               join cheques ch on d.id = ch.device_id group by d.product_name order by count(*) desc limit 1;
--9. Устройства с ценой выше средней цены для каждого типа
select d.device_type, d.product_name, d.price from devices d where d.price > (select avg(price)
                                                                              from devices de where de.device_type = d.device_type);
--10. Клиенты, купившие устройства типа LAPTOP
select distinct c.name from customers c
                                join cheques ch on c.id = ch.customer_id
                                join devices d on ch.device_id = d.id where d.device_type = 'LAPTOP';
--11. Использование CASE: Комментарий по категории устройства
select d.product_name,
       case d.category_type
           when 'Electronics' then 'Tech device'
           when 'HomeAppliance' then 'Home device'
           when 'Gaming' then 'Gaming device'
           else 'Other device'
           end as comment from devices d;
--12. Найти клиентов, которые покупали устройства только одной компании
select c.name from customers c
                       join cheques ch on c.id = ch.customer_id
                       join devices d on ch.device_id = d.id group by c.name having count(distinct d.product_company) = 1;
--13. Найти имя устройства, которое покупали все клиенты
select d.product_name from devices d
                               join cheques ch on d.id = ch.device_id group by d.product_name
having count(distinct ch.customer_id) = (select count(*) from customers);
