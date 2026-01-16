create database if not exists ss14project;
use ss14project;

create table students (
    studentid char(5) primary key,
    fullname varchar(50) not null,
    totaldebt decimal(10,2) default 0
);

create table subjects (
    subjectid char(5) primary key,
    subjectname varchar(50) not null,
    credits int check (credits > 0)
);

create table grades (
    studentid char(5),
    subjectid char(5),
    score decimal(4,2) check (score between 0 and 10),

    primary key (studentid, subjectid),

    foreign key (studentid) references students(studentid),
    foreign key (subjectid) references subjects(subjectid)
);


create table gradelog (
    logid int primary key auto_increment,
    studentid char(5),
    oldscore decimal(4,2),
    newscore decimal(4,2),
    changedatea datetime default current_timestamp
);

-- Insert Students
INSERT INTO Students (StudentID, FullName, TotalDebt) VALUES 
('SV01', 'Ho Khanh Linh', 5000000),
('SV03', 'Tran Thi Khanh Huyen', 0);

-- Insert Subjects
INSERT INTO Subjects (SubjectID, SubjectName, Credits) VALUES 
('SB01', 'Co so du lieu', 3),
('SB02', 'Lap trinh Java', 4),
('SB03', 'Lap trinh C', 3);

-- Insert Grades
INSERT INTO Grades (StudentID, SubjectID, Score) VALUES 
('SV01', 'SB01', 8.5), -- Passed
('SV03', 'SB02', 3.0); -- Failed


-- Cau 1
delimiter //

create trigger tg_checkscore
before insert on grades
for each row
begin
    if new.score < 0 then
        set new.score = 0;
    elseif new.score > 10 then
        set new.score = 10;
    end if;
end//

delimiter ;

-- Cau 2
start transaction;

insert into students (studentid, fullname)
values ('SV02', 'Ha Bich Ngoc');

update students
set totaldebt = 5000000
where studentid = 'SV02';

commit;

-- Cau 3
delimiter //

create trigger tg_loggradeupdate
after update on grades
for each row
begin
    if old.score <> new.score then
        insert into gradelog (studentid, oldscore, newscore, changedatea)
        values (old.studentid, old.score, new.score, now());
    end if;
end//

delimiter ;

-- Cau 4
delimiter //

create procedure sp_paytuition()
begin
    declare v_totaldebt decimal(10,2);

    start transaction;

    update students
    set totaldebt = totaldebt - 2000000
    where studentid = 'SV01';

    select totaldebt
    into v_totaldebt
    from students
    where studentid = 'SV01';

    if v_totaldebt < 0 then
        rollback;
    else
        commit;
    end if;
end//

delimiter ;


