DROP DATABASE kiemtradaugio;
create database kiemtradaugio;
use kiemtradaugio;

-- BẢNG STUDENTS
create table students (
    student_id varchar(5) primary key,
    full_name varchar(50) not null,
    total_debt decimal(10,2) default 0
);

-- BẢNG SUBJECTS 
create table subjects (
    subject_id varchar(5) primary key,
    subject_name varchar(50) not null,
    credits int check (credits > 0)
);

-- BẢNG GRADES
create table grades (
    student_id varchar(5),
    subject_id varchar(5),
    score decimal(4,2) check (score between 0 and 10),
    primary key (student_id, subject_id),
    foreign key (student_id) references students(student_id),
    foreign key (subject_id) references subjects(subject_id)
);

-- BẢNG GRADE_LOG
create table grade_log (
    log_id INT primary key auto_increment,
    student_id varchar(5),
    old_score decimal(4,2),
    new_score decimal(4,2),
    change_date datetime default current_timestamp,
    foreign key  (student_id)references students(student_id)
);

-- PHẦN A 
-- CÂU 1
delimiter //
create trigger tg_check_score
BEFORE INSERT on grades
for each row
begin
    if new.score < 0 then
        set new.score = 0;
    end if;
    if new.score > 10 then
        set new.score = 10;
    end if;
end //
delimiter ;

-- CÂU 2
start transaction;
insert into students(student_id, full_name)
values ('SV02', 'Ha Bich Ngoc');
update students
set total_debt = 5000000
where student_id = 'SV02';
commit;

-- PHẦN B
-- CÂU 3
delimiter //
create trigger tg_log_grade_update 
AFTER UPDATE on grades
for each row
begin
	insert into grade_log(student_id, old_score, new_score, change_date)
    values(old.student_id, old.score, new.score, now());
end //
delimiter ;

-- CÂU 4
delimiter //
create procedure sp_pay_tuition()
begin
 start transaction;
    update students
    set total_debt = total_debt - 2000000
    where student_id = 'SV01';
    if(select total_debt
	from students
	where student_id = 'SV01') < 0 then ROLLBACK ;
    else COMMIT;
    end if;
end //
delimiter ;

-- PHẦN C
-- CÂU 5
delimiter //
create trigger tg_prevent_pass_update
BEFORE UPDATE on grades
for each row 
begin
    if old.score >= 4.0 then SIGNAL SQLSTATE '45000'
	set message_text = 'không được phép sửa điểm';
    end if;
end //
delimiter ;

