#!/bin/bash
chcp 65001

sqlite3 movies_rating.db < db_init.sql

echo "1. Составить список фильмов, имеющих хотя бы одну оценку. Список фильмов отсортировать по году выпуска и по названиям. В списке оставить первые 10 фильмов."
echo "--------------------------------------------------------------------------------"
sqlite3 movies_rating.db -box -echo "SELECT m.title, m.year FROM movies m WHERE EXISTS (SELECT 1 FROM ratings r WHERE r.movie_id = m.id) ORDER BY CAST(m.year AS INTEGER), m.title LIMIT 10;"
echo ""

echo "2. Вывести список всех пользователей, фамилии (не имена!) которых начинаются на букву 'A'. Полученный список отсортировать по дате регистрации. В списке оставить первых 5 пользователей."
echo "--------------------------------------------------------------------------------"
sqlite3 movies_rating.db -box -echo "SELECT id, name, register_date FROM users WHERE substr(name, instr(name, ' ') + 1) LIKE 'A%' ORDER BY register_date LIMIT 5;"
echo ""

echo "3. Написать запрос, возвращающий информацию о рейтингах в более читаемом формате: имя и фамилия эксперта, название фильма, год выпуска, оценка и дата оценки в формате ГГГГ-ММ-ДД. Отсортировать данные по имени эксперта, затем названию фильма и оценке. В списке оставить первые 50 записей."
echo "--------------------------------------------------------------------------------"
sqlite3 movies_rating.db -box -echo "SELECT u.name AS expert, m.title, m.year, r.rating, strftime('%Y-%m-%d', r.timestamp, 'unixepoch') AS rating_date FROM ratings r JOIN users u ON u.id = r.user_id JOIN movies m ON m.id = r.movie_id ORDER BY u.name, m.title, r.rating LIMIT 50;"
echo ""

echo "4. Вывести список фильмов с указанием тегов, которые были им присвоены пользователями. Сортировать по году выпуска, затем по названию фильма, затем по тегу. В списке оставить первые 40 записей."
echo "--------------------------------------------------------------------------------"
sqlite3 movies_rating.db -box -echo "SELECT m.title, m.year, t.tag FROM tags t JOIN movies m ON m.id = t.movie_id ORDER BY CAST(m.year AS INTEGER), m.title, t.tag LIMIT 40;"
echo ""

echo "5. Вывести список самых свежих фильмов. В список должны войти все фильмы последнего года выпуска, имеющиеся в базе данных. Запрос должен быть универсальным, не зависящим от исходных данных (нужный год выпуска должен определяться в запросе, а не жестко задаваться)."
echo "--------------------------------------------------------------------------------"
sqlite3 movies_rating.db -box -echo "SELECT title, year FROM movies WHERE CAST(year AS INTEGER) = (SELECT MAX(CAST(year AS INTEGER)) FROM movies) ORDER BY title;"
echo ""

echo "6. Найти все драмы, выпущенные после 2005 года, которые понравились женщинам (оценка не ниже 4.5). Для каждого фильма в этом списке вывести название, год выпуска и количество таких оценок. Результат отсортировать по году выпуска и названию фильма."
echo "--------------------------------------------------------------------------------"
sqlite3 movies_rating.db -box -echo "SELECT m.title, m.year, COUNT(*) AS women_high_ratings FROM ratings r JOIN users u ON u.id = r.user_id JOIN movies m ON m.id = r.movie_id WHERE u.gender = 'female' AND r.rating >= 4.5 AND CAST(m.year AS INTEGER) > 2005 AND m.genres LIKE '%Drama%' GROUP BY m.id ORDER BY CAST(m.year AS INTEGER), m.title;"
echo ""

echo "7. Провести анализ востребованности ресурса – вывести количество пользователей, регистрировавшихся на сайте в каждом году. Найти, в каких годах регистрировалось больше всего и меньше всего пользователей."
echo "--------------------------------------------------------------------------------"
sqlite3 movies_rating.db -box -echo "SELECT substr(register_date, 1, 4) AS year, COUNT(*) AS users_count FROM users GROUP BY substr(register_date, 1, 4) ORDER BY year;"
echo "--------------------------------------------------------------------------------"
sqlite3 movies_rating.db -box -echo "WITH yearly AS (SELECT substr(register_date, 1, 4) AS year, COUNT(*) AS cnt FROM users GROUP BY substr(register_date, 1, 4)) SELECT year, cnt FROM yearly WHERE cnt = (SELECT MAX(cnt) FROM yearly) OR cnt = (SELECT MIN(cnt) FROM yearly);"
echo ""
