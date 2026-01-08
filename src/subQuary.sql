create table students
(
    id         serial primary key,
    first_name varchar,
    last_name  varchar,
    age        int,
    email      varchar unique,
    course     varchar,
    exam_point int
);

insert into students(first_name, last_name, age, email, course, exam_point)
VALUES ('Aidana', 'Turatbekova', 18, 'aidana@gmail.com', 'Java', 70),
       ('Nursultan', 'Suiunbekov', 18, 'nursultan@gmail.com', 'Java', 85),
       ('Elmirbek', 'Manabov', 20, 'elmirbek@gmail.com', 'Js', 85),
       ('Muhammad', 'Umetbekov', 25, 'muhammad@gmail.com', 'Js', 76),
       ('Adina', 'Erkinbek kyzy', 17, 'adina@gmail.com', 'Java', 100),
       ('Samagan', 'Ulukbekov', 21, 'samagan@gmail.com', 'Js', 60),
       ('Iskhak', 'Abdisattar uulu', 23, 'i@gmail.com', 'Java', 65),
       ('Jakypbek', 'Jamshitbek uulu', 20, 'j@gmail.com', 'Java', 95),
       ('Aizat', 'Duisheeva', 19, 'aizat@gmail.com', 'Js', 50),
       ('Nurisa', 'Mamirayim kyzy', 21, 'n@gmail.com', 'Java', 30);

select * from students where exam_point > (select avg(exam_point) from students);

select * from students where exam_point = (select max(exam_point) from students);

select * from students as s where exam_point = (select max(exam_point) from students  where s.course = course);

select * from students where course in(select course from students where course = 'Java');

select course, (select count(id) from students where course = s.course) from students s group by course;

select * from students where exam_point > (select avg(exam_point) from students) and age < (select avg(age) from students);