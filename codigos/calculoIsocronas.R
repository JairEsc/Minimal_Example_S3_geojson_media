isocronas=function(punto_referencia_fijo,modelo_accesibilidad=T.GC,crs=4326){
  isocronas_niveles_fijos=tryCatch({
    res_raster <- gdistance::accCost(T.GC, punto_referencia_fijo |> st_geometry() |> st_transform(st_crs("EPSG:32614")) |> unlist())
    
    contornos <- raster::rasterToContour(res_raster, levels = 10 * c(1:9)) |> 
      st_as_sf() |> 
      st_set_crs(st_crs("EPSG:32614"))
    contornos|> st_transform(crs)
  },
  error = function(e) {
    message("Error en accCost")
    return(NA)
  })

  return(isocronas_niveles_fijos)
}

##Ejemplo
i=sample(1:nrow(clues_hidalgo),size = 1)
punto_referencia_fijo=clues_hidalgo[i,]
isocronas(punto_referencia_fijo) |> raster::plot()

