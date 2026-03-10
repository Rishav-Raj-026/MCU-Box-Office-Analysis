-- ==============================================================================
-- Project: MCU Box Office and Critical Reception Analytics
-- Subject: Core Data Engineering & Metric Aggregation
-- Scope: Normalized Relational Modeling & BI Aggregation Queries
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- Phase 1: Relational Schema Architecture Deployment
-- Objective: Establish a fully normalized (3NF) architecture to ensure data integrity
--            across financial and reception domains.
-- ------------------------------------------------------------------------------

-- 1. Subject Master Data: Movies Entity
-- Stores core metadata independent of variable financial or critical reception.
CREATE TABLE IF NOT EXISTS Movies (
    MovieID INT PRIMARY KEY,
    Title VARCHAR(100) NOT NULL,
    ReleaseDate DATE NOT NULL,
    MCU_Phase INT NOT NULL
);

-- 2. Financial Metrics: BoxOffice Entity 
-- Stores absolute fiscal data. Partitioned from reception data for analytical clarity.
CREATE TABLE IF NOT EXISTS BoxOffice (
    BoxOfficeID INT PRIMARY KEY,
    MovieID INT NOT NULL,
    ProductionBudget BIGINT NOT NULL, -- Stored in USD absolute values
    GlobalGross BIGINT NOT NULL,      -- Stored in USD absolute values
    FOREIGN KEY (MovieID) REFERENCES Movies(MovieID)
);

-- 3. Critical Reception: Ratings Entity
-- Stores normalized continuous variables tracking consumer and critical consensus.
CREATE TABLE IF NOT EXISTS Ratings (
    RatingID INT PRIMARY KEY,
    MovieID INT NOT NULL,
    IMDb_Score DECIMAL(3, 1) NOT NULL,    -- Scale 0.0 - 10.0
    RottenTomatoes_Score INT NOT NULL,    -- Scale 0 - 100 
    FOREIGN KEY (MovieID) REFERENCES Movies(MovieID)
);

-- ------------------------------------------------------------------------------
-- Phase 2: Fundamental Data Ingestion
-- Objective: Populate foundational dimension and fact tables with historical data.
-- ------------------------------------------------------------------------------

-- Ingesting Core Dimensions (Movies)
INSERT INTO Movies (MovieID, Title, ReleaseDate, MCU_Phase) VALUES
(1, 'Iron Man', '2008-05-02', 1),
(2, 'The Avengers', '2012-05-04', 1),
(3, 'Guardians of the Galaxy', '2014-08-01', 2),
(4, 'Avengers: Age of Ultron', '2015-05-01', 2),
(5, 'Captain America: Civil War', '2016-05-06', 3),
(6, 'Black Panther', '2018-02-16', 3),
(7, 'Avengers: Infinity War', '2018-04-27', 3),
(8, 'Avengers: Endgame', '2019-04-26', 3),
(9, 'Spider-Man: No Way Home', '2021-12-17', 4),
(10, 'Doctor Strange in the Multiverse of Madness', '2022-05-06', 4);

-- Ingesting Financial Facts (BoxOffice)
INSERT INTO BoxOffice (BoxOfficeID, MovieID, ProductionBudget, GlobalGross) VALUES
(1, 1, 140000000, 585366247),
(2, 2, 220000000, 1518815515),
(3, 3, 170000000, 773350147),
(4, 4, 250000000, 1402809540),
(5, 5, 250000000, 1153337496),
(6, 6, 200000000, 1349926083),
(7, 7, 321000000, 2048359754),
(8, 8, 356000000, 2799439100),
(9, 9, 200000000, 1921847111),
(10, 10, 200000000, 955775804);

-- Ingesting Reception Facts (Ratings)
INSERT INTO Ratings (RatingID, MovieID, IMDb_Score, RottenTomatoes_Score) VALUES
(1, 1, 7.9, 94),
(2, 2, 8.0, 91),
(3, 3, 8.0, 92),
(4, 4, 7.3, 76),
(5, 5, 7.8, 90),
(6, 6, 7.3, 96),
(7, 7, 8.4, 85),
(8, 8, 8.4, 94),
(9, 9, 8.2, 93),
(10, 10, 6.9, 73);

-- ------------------------------------------------------------------------------
-- Phase 3: Advanced Business Intelligence Modeling
-- Objective: Execute complex multi-table aggregations utilizing window functions
--            to extract strategic operational insights.
-- ------------------------------------------------------------------------------

-- Query 1: Absolute Net Profitability & ROI Margin by Title
-- Generates a fundamental fiscal performance baseline per asset.
SELECT 
    m.Title,
    m.MCU_Phase,
    b.GlobalGross,
    b.ProductionBudget,
    (b.GlobalGross - b.ProductionBudget) AS NetProfitability_USD,
    ROUND(CAST((b.GlobalGross - b.ProductionBudget) AS FLOAT) / b.ProductionBudget * 100, 2) AS ROI_Margin_Percent
FROM 
    Movies m
JOIN 
    BoxOffice b ON m.MovieID = b.MovieID
ORDER BY 
    NetProfitability_USD DESC;

-- Query 2: Phase-Level Financial Aggregate & Average Return
-- Strategically groups fiscal data to evaluate the macro-level success of discrete 
-- organizational chapters (Phases).
SELECT 
    m.MCU_Phase,
    COUNT(m.MovieID) AS TotalFilmsReleased,
    SUM(b.ProductionBudget) AS Aggregate_Phase_Budget,
    SUM(b.GlobalGross) AS Aggregate_Phase_Revenue,
    SUM(b.GlobalGross - b.ProductionBudget) AS Aggregate_Phase_NetProfit,
    ROUND(AVG(CAST((b.GlobalGross - b.ProductionBudget) AS FLOAT) / b.ProductionBudget * 100), 2) AS Average_ROI_Per_Phase
FROM 
    Movies m
JOIN 
    BoxOffice b ON m.MovieID = b.MovieID
GROUP BY 
    m.MCU_Phase
ORDER BY 
    m.MCU_Phase ASC;

-- Query 3: Top Ranked Films per Phase by Composite Critical Score (Window Function)
-- Utilizes a densely ranked window partition to isolate the premier 
-- critically acclaimed asset within each distinct strategic phase.
WITH CompositeScoring AS (
    SELECT 
        m.Title,
        m.MCU_Phase,
        r.IMDb_Score,
        r.RottenTomatoes_Score,
        -- Normalizing IMDb to a 100-point scale for a unified composite average
        ROUND(((r.IMDb_Score * 10) + r.RottenTomatoes_Score) / 2.0, 2) AS Blended_Critical_Score
    FROM 
        Movies m
    JOIN 
        Ratings r ON m.MovieID = r.MovieID
),
RankedByPhase AS (
    SELECT 
        Title,
        MCU_Phase,
        Blended_Critical_Score,
        DENSE_RANK() OVER (PARTITION BY MCU_Phase ORDER BY Blended_Critical_Score DESC) AS Phase_Rank
    FROM 
        CompositeScoring
)
SELECT 
    Title,
    MCU_Phase,
    Blended_Critical_Score
FROM 
    RankedByPhase
WHERE 
    Phase_Rank = 1
ORDER BY 
    MCU_Phase ASC;
