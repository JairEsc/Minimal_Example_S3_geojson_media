library(sf)
clues_hidalgo="../../RISS_Salud_CEIEGH/outputs/confidenciales/ESTABLECIMIENTO_SALUD_202604.xlsx" |> 
  openxlsx::read.xlsx()

clues_hidalgo=clues_hidalgo|> 
  dplyr::filter(CLAVE.DE.LA.ENTIDAD=='13') 

clues_hidalgo=clues_hidalgo |> 
  dplyr::mutate(LATITUD=as.numeric(LATITUD),
                LONGITUD=as.numeric(LONGITUD))

clues_hidalgo=clues_hidalgo |> 
  dplyr::filter(LONGITUD<0 & LATITUD>0) |> 
  sf::st_as_sf(coords = c("LONGITUD","LATITUD"),crs=4326)

clues_hidalgo=clues_hidalgo |> 
  dplyr::filter(ESTATUS.DE.OPERACION=='EN OPERACION')
