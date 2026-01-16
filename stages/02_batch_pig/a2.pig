-- Loading the files from hdfs
trips = LOAD 'hdfs:///Input/Trips.txt' 
    USING PigStorage('\t') 
    AS (trip_id:int, taxi_id:int, company_id:int, dropoff_lat:float, dropoff_lon:float, distance_km:float, fare:float);

taxis = LOAD 'hdfs:///Input/Taxis.txt'
    USING PigStorage('\t')
    AS (taxi_id:int, license_plate:chararray, medallion_year:int, driver_rating:float);

companies = LOAD 'hdfs:///Input/Companies.txt'
    USING PigStorage('\t')
    AS (company_id:int, company_name:chararray);

-- Cleaning the trips data
trips_not_null = FILTER trips BY
    (trip_id IS NOT NULL) AND
    (taxi_id IS NOT NULL) AND
    (company_id IS NOT NULL) AND
    (dropoff_lat IS NOT NULL) AND 
    (dropoff_lon IS NOT NULL) AND
    (distance_km IS NOT NULL) AND
    (fare IS NOT NULL);

-- Removing outliers
trips_cleaned = FILTER trips_not_null BY
    (distance_km > 0) AND
    (distance_km <= 20) AND
    (fare >= 5);

-- Saving cleaned trips
STORE trips_cleaned INTO '/Output/clean_trips'
    USING PigStorage('\t');

-- Joining with taxis
trip_taxis = JOIN trips_cleaned BY taxi_id,
                  taxis BY taxi_id;

-- Joining with companies
trip_taxis_companies = JOIN trip_taxis BY trips_cleaned::company_id,
                            companies BY company_id;

-- Enrichment
enriched_trips = FOREACH trip_taxis_companies GENERATE
       trips_cleaned::taxi_id      AS taxi_id,
       companies::company_id       AS company_id,
       companies::company_name     AS company_name,
       taxis::driver_rating        AS driver_rating,
       trips_cleaned::distance_km  AS distance_km,
       trips_cleaned::fare         AS fare,
       trips_cleaned::dropoff_lat  AS dropoff_lat,
       trips_cleaned::dropoff_lon  AS dropoff_lon;

-- Save enriched trips
STORE enriched_trips INTO '/Output/enriched_trips'
       USING PigStorage('\t');

-- Group by company
company_group = GROUP enriched_trips BY (company_id, company_name);

-- Aggregation (rounding with *100/100.0 trick)
company_stats = FOREACH company_group GENERATE
        group.company_id AS company_id,
        group.company_name AS company_name,
        COUNT(enriched_trips) AS trip_count,
        (ROUND(SUM(enriched_trips.distance_km) * 100) / 100.0) AS total_distance_km,
        (ROUND(AVG(enriched_trips.distance_km) * 100) / 100.0) AS avg_distance_km,
        (ROUND(AVG(enriched_trips.fare) * 100) / 100.0) AS avg_fare;

-- Sort by trip_count, then company_name
company_stats_sorted = ORDER company_stats BY trip_count ASC, company_name ASC;

-- Store results
STORE company_stats_sorted INTO '/Output/company_stats'
    USING PigStorage('\t');

-- Registering fare_band.py
REGISTER 'fare_band.py' USING streaming_python AS myfuncs;

-- Adding fare band classification to trips
trips_with_fare_band = FOREACH enriched_trips GENERATE
        company_id,
        company_name,
        myfuncs.fare_band(fare) as fare_band;

-- Groupping by comapny name
grouped_taxis = GROUP trips_with_fare_band BY (company_id, company_name);

-- Count the number of trips in each fare broaden
company_band_stats = FOREACH grouped_taxis {
        low = FILTER trips_with_fare_band BY fare_band == 'Low';
        medium = FILTER trips_with_fare_band BY fare_band == 'Medium';
        high = FILTER trips_with_fare_band BY fare_band == 'High';

        GENERATE
            group.company_id AS company_id,
            group.company_name AS company_name,
            COUNT(low) as low_count,
            COUNT(medium) as medium_count,
            COUNT(high) as high_count;};

-- Store the final result
STORE company_band_stats INTO '/Output/fare_bands_by_company'
    USING PigStorage('\t');
