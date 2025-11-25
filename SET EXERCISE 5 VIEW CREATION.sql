sql
-- Drop the view if it exists
DROP VIEW IF EXISTS CW1.vw_TrailDetails;
GO

-- Create view to display comprehensive trail information
CREATE VIEW CW1.vw_TrailDetails AS
SELECT 
    t.TrailID,
    t.TrailName,
    t.Length,
    t.ElevationGain,
    t.RouteType,
    t.Difficulty,
    t.Duration,
    CAST(t.Description AS VARCHAR(MAX)) AS Description,
    t.CreateDate AS TrailCreateDate,
    u.UserID AS OwnerUserID,
    u.UserName AS OwnerName,
    u.Email AS OwnerEmail,
    u.Role AS OwnerRole,
    COUNT(DISTINCT lp.PointID) AS NumberOfLocationPoints,
    STRING_AGG(f.FeatureName, ', ') AS Features,
    STRING_AGG(a.ActivityName, ', ') AS Activities
FROM CW1.Trail t
INNER JOIN CW1.[User] u ON t.OwnerID = u.UserID
LEFT JOIN CW1.LocationPoint lp ON t.TrailID = lp.TrailID
LEFT JOIN CW1.TrailFeature tf ON t.TrailID = tf.TrailID
LEFT JOIN CW1.Feature f ON tf.FeatureID = f.FeatureID
LEFT JOIN CW1.TrailActivity ta ON t.TrailID = ta.TrailID
LEFT JOIN CW1.Activity a ON ta.ActivityID = a.ActivityID
GROUP BY 
    t.TrailID, t.TrailName, t.Length, t.ElevationGain, 
    t.RouteType, t.Difficulty, t.Duration, 
    CAST(t.Description AS VARCHAR(MAX)), 
    t.CreateDate,
    u.UserID, u.UserName, u.Email, u.Role;
GO

-- Display all trails with complete information
SELECT * FROM CW1.vw_TrailDetails
ORDER BY TrailName;

-- Display only Easy difficulty trails
SELECT 
    TrailName,
    Length,
    Difficulty,
    Features,
    Activities
FROM CW1.vw_TrailDetails
WHERE Difficulty = 'Easy'
ORDER BY Length;

-- Display details for a specific trail
SELECT 
    TrailName,
    Length,
    ElevationGain,
    RouteType,
    Difficulty,
    Duration,
    Description,
    OwnerName,
    NumberOfLocationPoints,
    Features,
    Activities
FROM CW1.vw_TrailDetails
WHERE TrailID = 1;

-- Verify the view returns correct number of trails
SELECT COUNT(*) AS TotalTrails FROM CW1.vw_TrailDetails;

-- Verify location point count is accurate
SELECT 
    TrailID,
    TrailName,
    NumberOfLocationPoints
FROM CW1.vw_TrailDetails
ORDER BY TrailID;
