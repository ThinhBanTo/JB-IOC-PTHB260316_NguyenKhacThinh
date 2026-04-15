-----PART1---------
--1: tao 4 bang
create table customer(
    customer_id varchar(5) primary key ,
    customer_full_name varchar(100) not null ,
    customer_email varchar(100) not null unique ,
    customer_phone varchar(15) not null ,
    customer_address varchar(255) not null
);

create table room(
    room_id varchar(5) primary key not null ,
    room_type varchar(50) not null ,
    room_price decimal(10,2) not null ,
    room_status varchar(20) not null ,
    room_area int
);


create table booking(
    booking_id serial primary key not null ,
    customer_id varchar(5) not null references customer(customer_id),
    room_id varchar(5)  not null references room(room_id),
    check_in_date date not null ,
    check_out_date date not null ,
    total_amount decimal(10,2)
);

create table payment(
    payment_id serial primary key not null ,
    booking_id int not null references booking(booking_id),
    payment_method varchar(50) not null ,
    payment_date date not null ,
    payment_amount decimal(10,2) not null
);

--2: chen du lieu:
--insert customer
insert into customer(customer_id, customer_full_name, customer_email, customer_phone, customer_address)
values ('C001','Nguyen Anh Tu','tu.nguyen@example.com','0912345678','Hanoi, Vietnam'),
       ('C002','Tran Thi Mai','mai.tran@example.com','0923456789','Ho Chi Minh, Vietnam'),
       ('C003','Le Minh Hoang','hoang.le@example.com','0934567890','Danang, Vietnam'),
       ('C004','Pham Hoang Nam','nam.pham@example.com','0945678901','Hue, Vietnam'),
       ('C005','Vu Minh Thu','thu.vu@example.com','0956789012','Hai Phong, Vietnam'),
       ('C006','Nguyen Thi Lan','lan.nguyen@example.com','0967890123','Quang Ninh, Vietnam'),
       ('C007','Bui Minh Tuan','tuan.bui@example.com','0978901234','Bac Giang, Vietnam'),
       ('C008','Pham Quang Hieu','hieu.pham@example.com','0989012345','Quang Nam, Vietnam'),
       ('C009','Le Thi Lan','lan.le@example.com','0990123456','Da Lat, Vietnam'),
       ('C010','Nguyen Thi Mai','mai.nguyen@example.com','0901234567','Can Tho, Vietnam');
--insert room
insert into room(room_id, room_type, room_price, room_status, room_area)
values ('R001','Single',100.0,'Available',25),
       ('R002','Double',150.0,'Booked',40),
       ('R003','Suite',250.0,'Available',60),
       ('R004','Single',120.0,'Booked',30),
       ('R005','Double',160.0,'Available',35);
--insert booking
insert into booking(customer_id, room_id, check_in_date, check_out_date, total_amount)
values ('C001','R001','2025-03-01','2025-03-05',400.0),
       ('C002','R002','2025-03-02','2025-03-06',600.0),
       ('C003','R003','2025-03-03','2025-03-07',1000.0),
       ('C004','R004','2025-03-04','2025-03-08',480.0),
       ('C005','R005','2025-03-05','2025-03-09',800.0),
       ('C006','R001','2025-03-06','2025-03-10',400.0),
       ('C007','R002','2025-03-07','2025-03-11',600.0),
       ('C008','R003','2025-03-08','2025-03-12',1000.0),
       ('C009','R004','2025-03-09','2025-03-13',480.0),
       ('C010','R005','2025-03-10','2025-03-14',800.0);
--insert payment:
insert into payment(booking_id, payment_method, payment_date, payment_amount)
values (1,'Cash','2025-03-05',400.0),
       (2,'Credit Card','2025-03-06',600.0),
       (3,'Bank Transfer','2025-03-07',1000.0),
       (4,'Cash','2025-03-08',480.0),
       (5,'Credit Card','2025-03-09',800.0),
       (6,'Bank Transfer','2025-03-10',400.0),
       (7,'Cash','2025-03-11',600.0),
       (8,'Credit Card','2025-03-12',1000.0),
       (9,'Bank Transfer','2025-03-13',480.0),
       (10,'Cash','2025-03-14',800.0);

--3:cap nhat du lieu
--tao view (co booking_id va total_amount thoa man dieu kien)
create or replace view update_booking_demo as
select booking.booking_id,room_price*(check_out_date-check_in_date) as total_amount_demo
from booking join room on booking.room_id = room.room_id
where booking.check_in_date<current_date and room_status='Booked';

update booking
set total_amount=total_amount_demo from update_booking_demo
where booking.booking_id=update_booking_demo.booking_id;
--check lai
select * from booking;

--4: xoa du lieu
delete
from payment
where payment_method='Cash' and payment.payment_amount<500;


-----PART2-----
--5
select customer_id,customer_full_name,customer_email,customer_phone,customer_address
from customer
order by customer_full_name asc;

--6
select room_id,room_type,room_price,room_area
from room
order by room_price desc;

--7
select booking.customer_id,customer_full_name,room.room_id,check_in_date,check_out_date
from customer join booking on customer.customer_id = booking.customer_id
            join room on booking.room_id = room.room_id;

--8
select booking.customer_id,customer_full_name,payment_method,sum(total_amount) as total_payment
from customer join booking on customer.customer_id = booking.customer_id
            join payment on booking.booking_id = payment.booking_id
group by booking.customer_id,customer_full_name,payment_method
order by total_payment desc;

--9
select *
from customer
order by customer_full_name limit 3 offset 1;

--10
select customer.customer_id,customer_full_name,count(room_id)
from booking join customer on booking.customer_id = customer.customer_id
group by customer.customer_id,customer_full_name
having count(room_id)>=2 and sum(total_amount)>1000;

--11
select room.room_id,room_type,room_price,sum(total_amount)
from booking join room on booking.room_id = room.room_id
group by room.room_id
having count(customer_id)>=3 and sum(total_amount)<1000;

--12
select customer.customer_id,customer_full_name,room_id,sum(total_amount)
from customer join booking on customer.customer_id = booking.customer_id
group by customer.customer_id,room_id
having sum(total_amount)>1000;

--13
select customer_id,customer_full_name,customer_email,customer_phone
from customer
where customer_full_name ilike '%Minh%' or customer_address ilike '%Hanoi%'
order by customer_full_name;

--14
select room_id,room_type,room_price
from room
order by room_price desc limit 5 offset 5;


-------PART3------
--15
create or replace view view_customer_booked as
select room.room_id,room_type,booking.customer_id,customer_full_name
from customer join booking on customer.customer_id = booking.customer_id
            join room on booking.room_id = room.room_id
where check_in_date<'2025-03-10';

--16
create or replace view view_customer_booked_2 as
select customer.customer_id,customer_full_name,room.room_id,room_area
from customer join booking on customer.customer_id = booking.customer_id
            join room on booking.room_id = room.room_id
where room_area>30;


-----PART4------
--17
create or replace function insert_booking()
returns trigger as $$
    declare
    begin
        if new.check_in_date>new.check_out_date then
            raise exception 'Ngày đặt phòng không thể sau ngày trả phòng được !';
        end if;
        return new;
    end;
$$ language plpgsql;
create or replace trigger check_insert_booking
before insert on booking
for each row
execute function insert_booking();
--test (bao loi)
insert into booking(customer_id, room_id, check_in_date, check_out_date, total_amount)
values ('C001','R001','2025-03-10','2025-03-09',200);

--18
create or replace function after_insert_booking()
returns trigger as $$
    declare
    begin
        update room
        set room_status='Booked'
        where room_id=new.room_id;

        return null;
    end;
$$ language plpgsql;

create or replace trigger update_room_status_on_booking
after insert on booking
for each row
execute function after_insert_booking();
--test
insert into booking(customer_id, room_id, check_in_date, check_out_date, total_amount)
values ('C001','R001','2025-03-10','2025-03-15',200);
select * from room; --room R001 thanh booked


-----PART5------
--19
create or replace procedure add_customer(
    p_customer_id varchar,
    p_customer_full_name varchar,
    p_customer_email varchar,
    p_customer_phone varchar,
    p_customer_address varchar
)language plpgsql as $$
    declare
    begin
        insert into customer(customer_id, customer_full_name, customer_email, customer_phone, customer_address)
        values (p_customer_id,p_customer_full_name,p_customer_email,p_customer_phone,p_customer_address);
    end;
$$;
--test
call add_customer('C011','Nguyen Khac Thinh','thinh@example.com','0352866196','Ha Noi, Vietnam');
select * from customer;

--20
create or replace procedure add_payment(
    p_booking_id int,
    p_payment_method varchar,
    p_payment_amount decimal,
    p_payment_date date
)language plpgsql as $$
    declare
    begin
        insert into payment(booking_id, payment_method, payment_date, payment_amount)
        values (p_booking_id,p_payment_method,p_payment_date,p_payment_amount);
    end;
$$;
--test
call add_payment(10,'Credit Card',1000,'2025-03-20');
select * from payment;