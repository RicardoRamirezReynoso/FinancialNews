# FinancialNews

Demo de noticias de mercado para iOS 17 o posterior. Abre FinancialNews.xcodeproj en Xcode 16 o posterior, deja que Swift Package Manager descargue Kingfisher y selecciona un simulador de iPhone.

Para configurar una copia nueva, abre Product → Scheme → Edit Scheme → Run → Arguments. Añade la variable de entorno FINNHUB_API_KEY con tu clave de Finnhub en un esquema privado (Shared desactivado). Ejecuta desde Xcode. La variable se inyecta al iniciar el proceso y no se compila en la aplicación. Para distribuir la app con una clave propia, sirve las noticias desde un backend que custodie la clave.

Después de cargar el listado por primera vez, desconecta la red y vuelve a abrir la app. SwiftData conserva los titulares y resúmenes de la última edición. Para conservar un artículo aunque deje de aparecer en el listado, pulsa su marcador y búscalo en Guardados. La app guarda también una copia de la foto si está disponible al guardarlo. El enlace a la fuente requiere conexión. Desliza la lista hacia abajo para actualizarla.
