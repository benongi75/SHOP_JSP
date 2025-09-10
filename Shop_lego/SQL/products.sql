-- LEGO products seed (replace or insert into `product`)
-- Run after creating table from product.sql

INSERT INTO product (product_id, name, unit_price, description, manufacturer, category, units_in_stock, `condition`, file, quantity) VALUES
('L100001','LEGO Classic',39900,'레고 클래식 베이직 세트','LEGO','Classic',120,'NEW','/static/img/legoimg/classic.png',0),
('L100002','LEGO Batman Mobile 01',89900,'배트맨 텀블러','LEGO','DC',50,'NEW','/static/img/legoimg/batmanmobile01.png',0),
('L100003','LEGO Batman Mobile 02',109900,'배트맨 배트모빌','LEGO','DC',35,'HOT','/static/img/legoimg/batmanmobile02.png',0),
('L100004','LEGO Batman Mobile 03',129900,'배트맨 배트포드','LEGO','DC',20,'HOT','/static/img/legoimg/batmanmobile03.png',0),
('L100005','LEGO Arkham Asylum',259900,'아캄 수용소','LEGO','DC',10,'BEST','/static/img/legoimg/batmanarkhamasylum.png',0),
('L100006','LEGO Animal Crossing',74900,'동물의 숲 마을','LEGO','Theme',80,'NEW','/static/img/legoimg/animalcrossing.png',0);
