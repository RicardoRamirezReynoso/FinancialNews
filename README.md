# FinancialNews

Aplicación móvil de noticias financieras desarrollada con Swift y SwiftUI que consume la API de Finnhub

## Demostración

<table>
  <tr>
    <td><b>Pantalla principal</b></td>
    <td><b>Detalle de la noticia</b></td>
    <td><b>Guardados</b></td>
  </tr>
      <tr>
      <td><img width="324" height="627" alt="Pantalla Inicio" src="https://github.com/user-attachments/assets/b4b9539a-3656-4010-9ee8-299b3d5fcfa5" /></td>
       <td><img width="327" height="626" alt="Pantalla Detalle" src="https://github.com/user-attachments/assets/42aa3e07-3b43-4790-9867-196619f95a3c" /></td>
       <td><img width="328" height="633" alt="Pantalla Favoritos" src="https://github.com/user-attachments/assets/55f9a941-45c1-4d97-8fe8-ccab3231f05f" /></td>
   </tr>
</table>

## Características

- Listado de noticias de mercado (General, Forex y Cripto)
- Detalle de artículo
- Guardar artículos para lectura offline
- Persistencia local con **SwiftData** (incluye caché de imágenes)
- Pull-to-refresh
- Manejo de estados (loading, error, empty, offline)

## Tecnologías

- Swift
- SwiftUI
- SwiftData
- URLSession + async/await
- Swift Package Manager
- Kingfisher

## Estructura del proyecto
FinancialNews/

├── App/                  # Punto de entrada y configuración de SwiftData

├── Models/               # Modelos SwiftData y DTOs

├── Networking/           # Cliente HTTP y servicios de API

├── Persistence/          # Capa de acceso a datos

├── Features/             # Pantallas (List, Detail, Saved)

├── Components/           # Vistas reutilizables

└── Utils/                # Constantes y extensiones

## Requisitos

- Xcode 16 o superior
- iOS 17 o superior
- Cuenta gratuita en [Finnhub](https://finnhub.io) para obtener una API Key

## Configuración

1. Clona el repositorio.
2. Abre `FinancialNews.xcodeproj` en Xcode.
3. Espera a que Swift Package Manager descargue las dependencias (Kingfisher).
4. Configura la API Key:
   - Ve a **Product → Scheme → Edit Scheme → Run → Arguments**
   - En **Environment Variables** añade:
     - Name: `FINNHUB_API_KEY`
     - Value: tu API key de Finnhub
   - Asegúrate de que el scheme **no** esté marcado como Shared (para no subir la key).
