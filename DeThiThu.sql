create database CarRentalManagement;
use CarRentalManagement;

create table Vehicles(
	vehicle_id varchar(25) primary key,
	vehicle_name varchar(100) not null,
	vehicle_type enum('Sedan', 'SUV', 'Van', 'Hatchback') not null,
	daily_rate decimal(10,2) check(daily_rate > 0) not null,
	status enum( 'Available', 'Rented', 'Maintenance') default 'Available'
);

create table Clients(
	client_id varchar(25) primary key,
	full_name varchar(225) not null,
	citizen_id varchar(13) unique,
	phone_number varchar(15) not null,
	register_date date default (current_date())
);

create table Rentals(
	rental_id varchar(25) primary key,
	client_id varchar(25) not null,
	vehicle_id varchar(25) not null,
	start_date date not null,
	expected_return_date date not null,
	total_amount decimal(10,2) check( total_amount > 0),
	status enum( 'Active', 'Completed', 'Cancelled') default 'Active',
    
    foreign key (client_id) references Clients(client_id),
    foreign key (vehicle_id) references Vehicles(vehicle_id)
);

create table Payments(
	payment_id varchar(25) primary key,
	rental_id varchar(25) not null,
	payment_date date not null,
	amount decimal(10,2) check(amount > 0),
	method enum('Cash', 'Card', 'Transfer'),
    
    foreign key(rental_id) references Rentals(rental_id)
);

create table Maintenance_Logs(
	log_id int primary key auto_increment,
	vehicle_id varchar(25),
	description text, 
	maintenance_date date not null,
	cost decimal(10,2) check (cost > 0),
    
	foreign key (vehicle_id) references Vehicles(vehicle_id)
);

insert into Vehicles(vehicle_id, vehicle_name, vehicle_type, daily_rate, status)
values('V001','Toyota Vios','Sedan',700000,'Available'),
('V002','Hyundai Tucson','SUV',1200000,'Rented'),
('V003','Ford Transit','Van',1800000,'Available'),
('V004','Mazda CX5','SUV',1300000,'Maintenance'),
('V005','Kia Morning','Hatchback',500000,'Available');


insert into Clients(client_id, full_name, citizen_id, phone_number, register_date)
values('C001','Nguyen Van An','001199900001',0901112223,'2024-01-15'),
('C002','Tran Thi Bich','001198800002',0988877766,'2024-06-20'),
('C003','Le Hoang Nam','001200000003',0903334445,'2025-03-10'),
('C004','Nguyen Minh Duc','001199500004',0355556667,'2023-12-05'),
('C005','Pham Thu Ha','001200100005',0779998881,'2026-01-01');


insert into Rentals(rental_id, client_id, vehicle_id, start_date, expected_return_date, total_amount, status)
values('R001','C001','V002','2025-01-10','2025-01-15', 6000000, 'Active'),
('R002','C002','V001','2025-02-05','2025-02-08', 2100000, 'Completed'),
('R003','C003','V003','2025-03-12','2025-03-15', 5400000, 'Completed'),
('R004','C004','V005','2024-12-20','2024-12-22', 1000000, 'Completed'),
('R005','C005','V004','2026-01-05','2026-01-10', 6500000, 'Cancelled');

insert into Rentals(rental_id, client_id, vehicle_id, start_date, expected_return_date, total_amount, status)
values('R006','C002','V002','2025-01-10','2025-01-15', 6000000, 'Active');

insert into Payments(payment_id, rental_id, payment_date, amount, method)
values('P001','R002','2025-02-08','2100000','Cash'),
('P002','R003','2025-03-15','5400000','Transfer'),
('P003','R004','2024-12-22','1000000','Cash'),
('P004','R001','2025-01-10','3000000','Transfer'),
('P005','R005','2026-01-05','2000000','Cash');

insert into Payments(payment_id, rental_id, payment_date, amount, method)
values('P006','R002','2025-02-08','2100000','Cash');

insert into Maintenance_Logs(log_id, vehicle_id, description, maintenance_date, cost)
values(1,'V004','Bao duong dong co','2025-12-01','1500000'),
(2,'V001','Thay dau may','2023-11-15','300000'),
(3,'V003','Kiem tra phanh','2024-05-20','700000'),
(4,'V005','Ve sinh noi that','2023-10-10','200000'),
(5,'V002','Sua dieu hoa','2025-01-05','900000');


-- câu update 
update Vehicles 
set daily_rate = daily_rate + daily_rate*0.1
where vehicle_type = 'SUV';
select * from Vehicles;

-- Câu Delete
delete from Maintenance_Logs
where cost < 500000 and maintenance_date < '2024-01-01';
select * from Maintenance_Logs;

-- Phân 2
-- câu 1
select * from Rentals
where start_date between '2025-01-01' and '2025-03-31';

-- Câu 2
select full_name, phone_number from Clients
where full_name like 'Nguyen%' and year(register_date) < 2025;

-- câu 3
select * from Payments 
order by amount desc
limit 4
offset 2;

-- Phần 3
-- câu 1
select vehicle_name, vehicle_type, start_date,total_amount from Vehicles
left join Rentals on Vehicles.vehicle_id = Rentals.vehicle_id;

-- cau 2

select full_name, sum(amount) as Tong_chi  from Payments
join Rentals on Payments.rental_id = Rentals.rental_id
join Clients on Rentals.client_id = Clients.client_id
group by full_name
having Tong_chi > 2000000;


select vehicle_name, count(rental_id) as Luot_thue  from Vehicles
join Rentals on Vehicles.vehicle_id = Rentals.vehicle_id
group by vehicle_name
order by Luot_thue desc
limit 1;

-- phần 4
-- câu 1
create index idx_rental_dates  on Rentals( start_date, expected_return_date);

-- câu 2
-- tên xe loại xe tổng số lần thuê tổng doanh thu
create view vw_vehicle_status_summary as
	select vehicle_name, vehicle_type, count(rental_id), sum(total_amount)
    from Rentals 
    left join Vehicles on Rentals.vehicle_id = Vehicles.vehicle_id
    group by vehicle_name, vehicle_type;
select * from vw_vehicle_status_summary;

-- Phần 5

DELIMITER //
create trigger trg_after_payment_insert
after insert on Payments
for each row
begin
	update Rentals 
    set status = 'Completed' where rental_id = new.rental_id;
    
    update Vehicles 
    set status = 'Available' where vehicle_id = (select vehicle_id from Rentals where rental_id = new.rental_id);
end //

-- câu 2


DELIMITER ;



