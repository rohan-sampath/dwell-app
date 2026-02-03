# Geographic Data Resources

This directory should contain GeoJSON boundary data for:

## Required Files

### 1. `us_states.geojson`
- **Description**: Boundaries for all 50 US states
- **Source**: Natural Earth Data (https://www.naturalearthdata.com/downloads/110m-cultural-vectors/)
  - OR US Census Bureau (https://www.census.gov/geographies/mapping-files/time-series/geo/cartographic-boundary.html)
- **Format**: GeoJSON with state polygons
- **Size**: ~5MB (after simplification)

### 2. `us_counties.geojson`
- **Description**: Boundaries for all 3,143 US counties
- **Source**: US Census Bureau TIGER/Line Shapefiles
  - URL: https://www.census.gov/geographies/mapping-files/time-series/geo/tiger-line-file.html
- **Format**: GeoJSON with county polygons
- **Size**: ~15-20MB (after simplification)
- **Note**: Large file, consider progressive loading or simplification

### 3. `london_boroughs.geojson`
- **Description**: Boundaries for 33 London boroughs
- **Source**: London Datastore
  - URL: https://data.london.gov.uk/dataset/statistical-gis-boundary-files-london
  - OR OpenStreetMap
- **Format**: GeoJSON with borough polygons
- **Size**: ~500KB

## Data Processing Steps

Before adding these files to the app:

1. **Download raw data** from sources above
2. **Convert to GeoJSON** if not already in that format (use ogr2ogr or QGIS)
3. **Simplify polygons** to reduce file size:
   ```bash
   mapshaper input.geojson -simplify 10% -o output.geojson
   ```
   Or use online tools like: https://mapshaper.org/
4. **Validate** the GeoJSON files
5. **Test** point-in-polygon detection with sample coordinates

## Alternative: Use Seed Data

For development/testing, the app initializes with sample locations. You can test the app without full boundary data by:

1. Using the sample states, counties, and boroughs in `DwellApp.swift`
2. Manually entering visits in the app
3. Testing the UI and basic functionality

Once you have production-ready GeoJSON files, replace the seed data loading with:

```swift
func loadGeoJSONData(filename: String) -> Data? {
    guard let url = Bundle.main.url(forResource: filename, withExtension: "geojson") else {
        return nil
    }
    return try? Data(contentsOf: url)
}
```

## Important Notes

- **App Size**: Full boundary data will add ~25MB to app size
- **Loading Time**: Consider lazy loading or progressive loading for large datasets
- **Accuracy**: Simplify polygons to balance accuracy vs performance (~100m tolerance is acceptable)
- **Attribution**: Include proper attribution in the app for data sources

## Testing Coordinates

Use these coordinates to test boundary detection:

### US States
- **California**: 37.7749° N, -122.4194° W (San Francisco)
- **New York**: 40.7128° N, -74.0060° W (New York City)
- **Texas**: 29.7604° N, -95.3698° W (Houston)

### US Counties
- **San Francisco County, CA**: 37.7749° N, -122.4194° W
- **New York County, NY**: 40.7589° N, -73.9851° W (Manhattan)

### London Boroughs
- **Westminster**: 51.4975° N, -0.1357° W
- **Camden**: 51.5424° N, -0.1280° W
- **Islington**: 51.5416° N, -0.1022° W
