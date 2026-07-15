Pequeñísimo ejemplo de cómo usar AWS S3 para guardar archivos .geojson que serán leídos por una app web  través de cloudFront

# Ejemplo particular: 
## Isocronas a centros de salud. 
Un centro de salud se identifica a través de una clave CLUES, que incluye información de geolocalización (lat + long). Se utiliza un modelo de accesibilidad para medir distancias en tiempo (propio) o por ejemplo, con funciones externas como OSMIsochrone / MapBox- Isochrone

Se definen cortes a tiempo discreto alrededor del CLUES en los minutos 10,20,...,90. 
Cada corte define un polígono.
El conjunto de 9 polígonos define el objeto S3 a guardar, que deberá ser identificable a través del CLUES. 

## Ejemplo gráfico
![Figura1](algunas_imagenes/isocronas.png)

## AWS
Creamos un bucket de S3 con opciones default. **media.vector.isocronas.clues.bucket**

Creamos una Distribution on CloudFront: **distribCloudFrontCLUES**
Specify origin: 
- Amazon S3
- S3 origin: **media.vector.isocronas.clues.bucket**
- Settings: Default
Enable security: Default

Lo anterior nos define un Distribution domain name: 
- ---.cloudfront.net

En CloudFront -> Functions: 
Creamos función : **soloPosit**
```
 function handler(event) {
    var request = event.request;
    var headers = request.headers;
    var dominiosPermitidos = ["jaires.github.io","localhost", 
        "127.0.0.1"]; 

    var referer = headers.referer ? headers.referer.value : "";

    if (referer === "") {
        return request;
    }

    // Revisar si el referer contiene alguno de los dominios de la lista
    for (var i = 0; i < dominiosPermitidos.length; i++) {
        if (referer.indexOf(dominiosPermitidos[i]) !== -1) {
            return request; // Dominio encontrado, permitir acceso
        }
    }

    // Si no coincidió con ninguno, bloquear
    return {
        statusCode: 403,
        statusDescription: 'Forbidden',
        headers: {
            'content-type': { value: 'text/plain' }
        }
    };
} 
```

Publicar y asociar a la distribución (default). 

## Generación inicial de polígonos
Se hace en R. Damos por hecho la existencia del modelo almacenado en .rds. 

### Inputs
Los cLUES son información abierta. Se puede consultar en [dgis.salud](http://www.dgis.salud.gob.mx/contenidos/intercambio/clues_gobmx.html). 
Se filtra a Hidalgo por conveniencia del modelo de Accesibilidad disponible.

### Código
Se calculan las isocronas y se guarda como .geojson en outputs, con el nombre del CLUES para identificarlo.

### Outputs
CLUES.geojson, con 9 rwnglones y geometría tipo multi-linestring

### Carga a AWS S3. 
Se pueden cargar masivamente como archivos o hacer un código para exportarlos.

