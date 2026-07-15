#Para cada clues, se calcula su isocrona y se guarda como geojson
library(leaflet)
leaflet() |> addTiles() |> 
  addCircleMarkers(data=clues_hidalgo[1:10,],radius = 10)
clues_hidalgo[1:10,] |> 
  apply(MARGIN = 1,
        FUN=\(row){
          isocronas_i=isocronas(punto_referencia_fijo = row)
          
          st_write(isocronas_i,
                   paste0("outputs/",row$CLUES,".geojson"),driver='GeoSJON' )
        })

for(i in 1:10){
  isocronas_i=clues_hidalgo[i,] |> isocronas()
  st_write(isocronas_i,
           paste0("outputs/",clues_hidalgo[i,]$CLUES,".geojson"),driver='GeoJSON' )
}
