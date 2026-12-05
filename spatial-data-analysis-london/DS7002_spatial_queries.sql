-- DS7002 Spatial Data Analysis (CW1) — SpatiaLite SQL queries
-- Saikiran Thota, MSc Data Science, University of East London
-- Spatial queries run against the London boroughs SQLite database (test.sqlite).
-- Source document: DS7002 CW1 Portfolio of Practical Exercises.
-- QGIS / GeoDa were used alongside these queries for mapping, Voronoi
-- polygons, raster calculation, hotspot analysis and spatial regression.

-- Task 1: Spatial extent of London — largest/smallest boroughs,
-- population density, and north/south/east/west extents.
SELECT Name, Region, Area(Geometry)/1000000 AS AreaSqKm,
Population/(Area(Geometry)/1000000) AS PopDensity,
MbrMaxY(Geometry) AS North, MbrMinY(Geometry) AS South,
MbrMaxX(Geometry) AS East, MbrMinX(Geometry) AS West
FROM london_boroughs ORDER BY AreaSqKm DESC;

-- Task 4: Businesses/services within boroughs (points within polygons) —
-- count of credit unions in each London borough.
SELECT b.Name AS Borough, COUNT(c.PK_UID) AS CreditUnionCount
FROM london_boroughs b
LEFT JOIN credit_union c ON Contains(b.Geometry, c.Geometry)
GROUP BY b.Name ORDER BY CreditUnionCount DESC;

-- Task 6: Motorways across London boroughs (intersection).
SELECT m.Name AS Motorway, b.Name AS LondonBorough, b.Region, m.Direction
FROM motorway m, london_boroughs b
WHERE Intersects(m.Geometry, b.Geometry) ORDER BY m.Name, b.Name;

-- Task 7: Tube stations near motorways (distance between points and lines) —
-- stations within 1 km of a motorway.
SELECT m.Name AS Motorway, s.Name AS Station, s.Line,
Distance(s.Geometry, m.Geometry)/1000 AS DistanceKm
FROM motorway m, undergroundstations s
WHERE Distance(s.Geometry, m.Geometry) < 1000
ORDER BY m.Name, DistanceKm;

-- Task 8: Buffer zones around motorways — 1 km buffers, and 1–2.5 km rings.
CREATE TABLE motorway_buffers AS
SELECT Name, CastToMultipolygon(Buffer(Geometry,1000)) AS geom_1km FROM motorway;

SELECT Name, Difference(Buffer(Geometry,2500),Buffer(Geometry,1000)) AS ring FROM motorway;

-- Session 6, Task 6: QGIS Field Calculator expressions used for
-- population density and household size (not SQL, kept here for reference).
-- popdensity = "Pop" / ("HECTARES" / 100)   -- persons per sq. km
-- hh_size    = round("Pop" / "HH")           -- avg persons per household
