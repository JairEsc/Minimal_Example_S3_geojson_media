#Ejemplo mínimo
library(shiny)
library(leaflet)
library(httr)
library(geojsonio)
library(sf)

ui <- fluidPage(
  leafletOutput("map", height = "600px"),
  verbatimTextOutput("geojson_url"),
  verbatimTextOutput("load_status")
)

server <- function(input, output, session) {
  clues <- clues_hidalgo[1:10, ]

  lng_name <- get_coord_name(clues, c("LONGITUD", "longitude", "LON", "lon", "X"))
  lat_name <- get_coord_name(clues, c("LATITUD", "latitude", "LAT", "lat", "Y"))

  output$map <- renderLeaflet({
    leaflet(clues) %>%
      addTiles() %>%
      addMarkers(
        lng = as.formula(paste0("~", lng_name)),
        lat = as.formula(paste0("~", lat_name)),
        label = ~as.character(CLUES),
        layerId = ~as.character(CLUES)
      )
  })

  observeEvent(input$map_marker_click, {
    click <- input$map_marker_click
    clue_id <- as.character(click$id)
    if (is.null(clue_id) || clue_id == "") return()

    cloudfront_base <- "https://---.cloudfront.net"
    geojson_url <- paste0(cloudfront_base, "/", clue_id, ".geojson")

    output$geojson_url <- renderText(geojson_url)
    output$load_status <- renderText("Loading GeoJSON...")

    req <- try(GET(geojson_url), silent = TRUE)
    if (inherits(req, "try-error") || status_code(req) != 200) {
      output$load_status <- renderText("Failed to download GeoJSON")
      return()
    }
    tmp <- tempfile(fileext = ".geojson")
    writeBin(content(req, "raw"), tmp)
    geo <- try(geojson_read(tmp, what = "sp"), silent = TRUE)
    if (inherits(geo, "try-error")) {
      output$load_status <- renderText("Invalid GeoJSON")
      return()
    }

    leafletProxy("map") %>%
      clearShapes() %>%
      addPolygons(data = geo, color = "blue", weight = 2)

    output$load_status <- renderText(paste("Loaded", clue_id))
  })
}

shinyApp(ui, server)
