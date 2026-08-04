# Calculadora Científica & Matricial Premium

Una aplicación multiplataforma moderna y premium construida con **Flutter** y **Dart**, que proporciona herramientas matemáticas avanzadas con un diseño táctil glassmorphism (vidrio esmerilado) fluido y totalmente responsivo.

Esta app fue convertida de su versión web original a Flutter, manteniendo toda la lógica matemática del parser matemático personalizado y adaptando el diseño a dispositivos móviles, tabletas y computadoras de escritorio.

---

## 🚀 Características Principales

### 1. Calculadora Científica
- **Motor de Parseo Personalizado:** Utiliza una implementación en Dart del algoritmo **Shunting-Yard** con conversión RPN (Reverse Polish Notation) para evaluar operaciones matemáticas con precisión.
- **Operaciones Avanzadas:** Soporta funciones trigonométricas (`sin`, `cos`, `tan`, `asin`, `acos`, `atan`), logaritmos (`ln`, `log`), raíces (`sqrt`), factoriales (`x!`), potencias (`xʸ`, `x²`, `x³`) y constantes (`π`, `e`).
- **Modos de Ángulo:** Alternancia rápida entre Grados (`DEG`) y Radianes (`RAD`).
- **Controles de Memoria:** Soporte de almacenamiento de memoria completo (`MC`, `MR`, `M+`, `M-`, `MS`).

### 2. Calculadora de Matrices
- **Matrices 2x2 Interactivas:** Celdas dinámicas para entrada de datos numéricos en las matrices A y B.
- **Ajuste de Dimensiones:** Permite seleccionar dimensiones entre 1x1 y 2x2 dinámicamente.
- **Operaciones Matriciales:** Suma (`A+B`), Resta (`A-B`), Multiplicación (`A×B`), Transpuesta (`Aᵀ`), Determinante (`det`) e Inversa (`A⁻¹`).
- **Aritmética Escalar:** Multiplicación por escalar `k`, con la posibilidad de importar el valor `k` directamente desde la pantalla de la calculadora científica.
- **Copiar y Transferir:** Opciones para copiar la matriz resultado de vuelta a A o B, o enviar el resultado escalar al visor de la calculadora.

### 3. Historial de Operaciones
- Lista de operaciones recientes clasificada con etiquetas de tipo (`CIENTÍFICA` o `MATRICES`).
- Al presionar un registro del historial, este se carga automáticamente en el módulo correspondiente (e incluye cambio automático de pestaña en móviles).
- Persistencia local del historial utilizando `shared_preferences`.

---

## 🏛️ Arquitectura de la Aplicación

El proyecto sigue una estructura limpia y reactiva en la carpeta `lib/`:

*   **`main.dart`**: Punto de entrada de la aplicación. Configura la estética visual oscura general, la tipografía corporativa y el comportamiento de la barra de estado del sistema.
*   **`models/`**: Contiene la definición de datos (ej. [HistoryItem](file:///Users/oscarcaloca/HERD/CALCULADORA%20CIENTIFICA/lib/models/history_item.dart)) y su serialización a formato JSON para persistencia.
*   **`utils/`**: Alberga los motores lógicos y matemáticos:
    - [math_parser.dart](file:///Users/oscarcaloca/HERD/CALCULADORA%20CIENTIFICA/lib/utils/math_parser.dart): Tokenizer, Shunting-Yard Parser y postfix evaluator.
    - [matrix_ops.dart](file:///Users/oscarcaloca/HERD/CALCULADORA%20CIENTIFICA/lib/utils/matrix_ops.dart): Operaciones aritméticas y métodos matriciales.
    - [calculator_state.dart](file:///Users/oscarcaloca/HERD/CALCULADORA%20CIENTIFICA/lib/utils/calculator_state.dart): Estado centralizado y reactivo de la aplicación que hereda de `ChangeNotifier` (gestión de estado nativa de Flutter).
*   **`widgets/`**: Elementos visuales reutilizables:
    - [glass_container.dart](file:///Users/oscarcaloca/HERD/CALCULADORA%20CIENTIFICA/lib/widgets/glass_container.dart): Diseña el efecto glassmorphism premium con gradientes de borde y difuminado por software (`BackdropFilter`).
    - [calc_button.dart](file:///Users/oscarcaloca/HERD/CALCULADORA%20CIENTIFICA/lib/widgets/calc_button.dart): Estila y anima los botones (efecto de rebote/escala al pulsarse).
*   **`screens/`**: Vistas principales de la app ([home_screen.dart](file:///Users/oscarcaloca/HERD/CALCULADORA%20CIENTIFICA/lib/screens/home_screen.dart), [scientific_screen.dart](file:///Users/oscarcaloca/HERD/CALCULADORA%20CIENTIFICA/lib/screens/scientific_screen.dart), [matrix_screen.dart](file:///Users/oscarcaloca/HERD/CALCULADORA%20CIENTIFICA/lib/screens/matrix_screen.dart), [history_screen.dart](file:///Users/oscarcaloca/HERD/CALCULADORA%20CIENTIFICA/lib/screens/history_screen.dart)). La vista `HomeScreen` actúa como controlador responsivo cambiando de layout por pestañas a grid de columnas según el ancho de pantalla mediante `LayoutBuilder`.

---

## 🛠️ Comandos Principales de Flutter

Utiliza los siguientes comandos en tu terminal (asegúrate de estar en el directorio raíz de la aplicación) para correr y mantener tu app al día:

### 1. Gestión de Dependencias
*   **Instalar dependencias:** Descarga todas las librerías configuradas en el archivo `pubspec.yaml`.
    ```bash
    flutter pub get
    ```
*   **Ver dependencias obsoletas:** Muestra cuáles librerías de tu app tienen actualizaciones disponibles en pub.dev.
    ```bash
    flutter pub outdated
    ```
*   **Actualizar dependencias:** Actualiza tus paquetes automáticamente respetando las restricciones del archivo.
    ```bash
    flutter pub upgrade
    ```

### 2. Ejecutar la Aplicación
*   **Ejecutar en tu dispositivo o emulador por defecto:**
    ```bash
    flutter run
    ```
*   **Ejecutar específicamente en el navegador web (Chrome):**
    ```bash
    flutter run -d chrome
    ```
*   **Ejecutar específicamente como aplicación macOS nativa:**
    ```bash
    flutter run -d macos
    ```

### 3. Calidad de Código y Análisis
*   **Analizar el código:** Revisa estáticamente tu código Dart en busca de errores de sintaxis, advertencias o malas prácticas.
    ```bash
    flutter analyze
    ```
*   **Formatear automáticamente el código:** Aplica el formato estándar de Dart a todos los archivos del proyecto.
    ```bash
    flutter format .
    ```

### 4. Compilación para Producción (Build)
*   **Compilar para la Web:** Genera los archivos estáticos listos para desplegar en producción en la carpeta `build/web/`.
    ```bash
    flutter build web
    ```
*   **Compilar para macOS:** Compila la aplicación de escritorio nativa firmada para macOS.
    ```bash
    flutter build macos
    ```
*   **Compilar para Android (APK):** Genera el instalador APK ejecutable en emuladores o móviles Android.
    ```bash
    flutter build apk
    ```

---

## 🤖 Preparación y Generación del Android App Bundle (AAB) para Play Store

Para publicar la aplicación en Google Play Store, es necesario compilarla en formato **Android App Bundle (.aab)** y firmarla digitalmente. Sigue estos pasos para configurarlo:

### Paso 1: Generar una clave de firma (Keystore)
Si aún no tienes una firma digital de producción, puedes generarla desde la terminal con `keytool`.

En **macOS**:
```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

> [!WARNING]
> Guarda el archivo `upload-keystore.jks` en un lugar seguro y no lo subas al repositorio de código. Tampoco olvides la contraseña.

### Paso 2: Crear el archivo de propiedades de clave
Crea un archivo llamado `key.properties` dentro de la carpeta `/android/` (al mismo nivel que `local.properties` y `build.gradle.kts`) con la siguiente configuración:

```properties
storePassword=TU_CONTRASEÑA_DEL_KEYSTORE
keyPassword=TU_CONTRASEÑA_DE_LA_LLAVE
keyAlias=upload
storeFile=/Users/TU_USUARIO/upload-keystore.jks
```

> [!IMPORTANT]
> Reemplaza `TU_CONTRASEÑA_DEL_KEYSTORE`, `TU_CONTRASEÑA_DE_LA_LLAVE` y `TU_USUARIO` con tus datos reales. Asegúrate de que `key.properties` no esté en git (ya ha sido ignorado en el `.gitignore` por seguridad).

### Paso 3: Configurar el firmado en Gradle (Kotlin DSL)
Edita el archivo [build.gradle.kts](file:///Users/oscarcaloca/HERD/CALCULADORA-CIENTIFICA/android/app/build.gradle.kts) para cargar y usar tu clave de firma en la compilación de producción.

1. Al inicio del archivo, añade las importaciones necesarias:
   ```kotlin
   import java.util.Properties
   import java.io.FileInputStream
   ```
2. Antes del bloque `android {`, añade el código para leer `key.properties`:
   ```kotlin
   val keystorePropertiesFile = rootProject.file("key.properties")
   val keystoreProperties = Properties()
   if (keystorePropertiesFile.exists()) {
       FileInputStream(keystorePropertiesFile).use { stream ->
           keystoreProperties.load(stream)
       }
   }
   ```
3. Dentro de `android {`, configura `signingConfigs` y actualiza la sección `buildTypes`:
   ```kotlin
   android {
       // ...

       signingConfigs {
           create("release") {
               val storeFilePath = keystoreProperties.getProperty("storeFile")
               if (!storeFilePath.isNullOrEmpty()) {
                   storeFile = file(storeFilePath)
               }
               keyAlias = keystoreProperties.getProperty("keyAlias") ?: ""
               keyPassword = keystoreProperties.getProperty("keyPassword") ?: ""
               storePassword = keystoreProperties.getProperty("storePassword") ?: ""
           }
       }

       buildTypes {
           release {
               signingConfig = if (keystorePropertiesFile.exists()) {
                   signingConfigs.getByName("release")
               } else {
                   signingConfigs.getByName("debug")
               }
           }
       }
   }
   ```

### Paso 4: Generar el App Bundle (AAB)
Una vez configurada la firma, ejecuta el siguiente comando en la raíz del proyecto para compilar el bundle firmado:

```bash
flutter build appbundle
```

El archivo generado estará listo para subirse a Google Play Console en la siguiente ruta:
`build/app/outputs/bundle/release/app-release.aab`

