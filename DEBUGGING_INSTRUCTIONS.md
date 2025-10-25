# 🔍 Instrucciones de Debugging - Problema de Carrito

## 🚨 Problema Identificado
Al agregar 2 productos en la pantalla de categorías y luego regresar al home, la aplicación se traba con una excepción no reconocible.

## 🛠️ Sistema de Debugging Implementado

### 1. **Breakpoints Estratégicos**
Se han implementado 10 breakpoints específicos para rastrear el problema:

- **Breakpoint 1**: Antes de agregar producto al carrito
- **Breakpoint 2**: Después de agregar producto al carrito  
- **Breakpoint 3**: Antes de navegar al home
- **Breakpoint 4**: Después de navegar al home
- **Breakpoint 5**: Error detectado
- **Breakpoint 6**: Estado del carrito
- **Breakpoint 7**: Estado del usuario
- **Breakpoint 8**: Widget lifecycle
- **Breakpoint 9**: Provider state change
- **Breakpoint 10**: Memoria

### 2. **Logging Detallado**
- Todos los controladores ahora tienen logging completo
- Captura de call stack en todas las excepciones
- Logging de navegación y cambios de estado

### 3. **Pantalla de Debug**
Accede a la consola de debug:
1. Ejecuta la app en modo debug: `flutter run --debug`
2. Abre el drawer (menú hamburguesa)
3. Busca "Debug Console"
4. Navega por las pestañas para ver logs en tiempo real

## 🔍 Pasos para Reproducir y Debuggear

### Paso 1: Ejecutar con Debugging
```bash
flutter run --debug --verbose
```

### Paso 2: Reproducir el Problema
1. Ve a la pantalla de categorías
2. Agrega el primer producto al carrito
3. Agrega el segundo producto al carrito
4. Regresa al home (usando el botón de navegación)

### Paso 3: Monitorear Logs
1. Abre la Debug Console desde el drawer
2. Ve a la pestaña "Logs"
3. Filtra por tag "BREAKPOINT" para ver los breakpoints
4. Filtra por tag "CART" para ver operaciones del carrito
5. Filtra por tag "NAVIGATION" para ver navegación

### Paso 4: Analizar Errores
1. Ve a la pestaña "Errores" en Debug Console
2. Revisa el call stack completo
3. Identifica el punto exacto donde falla

## 🎯 Puntos Críticos a Monitorear

### 1. **Agregar al Carrito**
```dart
// Breakpoint 1: Antes de agregar
DebugBreakpoints.beforeAddToCart(product, context);

// Operación del carrito
cartController.addToCart(product);

// Breakpoint 2: Después de agregar
DebugBreakpoints.afterAddToCart(product, cartController.itemCount);
```

### 2. **Navegación al Home**
```dart
// Breakpoint 3: Antes de navegar
DebugBreakpoints.beforeNavigateToHome();

// Navegación
navigateToHome();

// Breakpoint 4: Después de navegar
DebugBreakpoints.afterNavigateToHome();
```

### 3. **Estado del Usuario**
```dart
// Breakpoint 7: Estado del usuario
DebugBreakpoints.userState(userId, isLoggedIn);
```

## 🚨 Posibles Causas del Problema

### 1. **Problema de Context**
- Context usado después de dispose
- Navigator usado incorrectamente

### 2. **Problema de Provider**
- UserDataManager no inicializado correctamente
- CartController no disponible

### 3. **Problema de Estado**
- Estado inconsistente entre pantallas
- NotifyListeners() llamado incorrectamente

### 4. **Problema de Memoria**
- Referencias circulares
- Objetos no liberados

## 🔧 Comandos de Debugging

### Ver Logs en Tiempo Real
```bash
flutter logs
```

### Analizar Código
```bash
flutter analyze
```

### Hot Reload con Debugging
```bash
# En la consola de Flutter, presiona 'r' para hot reload
# Presiona 'R' para hot restart
```

## 📊 Información de Debugging

### Tags de Logs Disponibles
- `BREAKPOINT`: Breakpoints específicos
- `CART`: Operaciones del carrito
- `NAVIGATION`: Navegación entre pantallas
- `USER_DATA`: Gestión de usuarios
- `HOME`: Pantalla principal
- `CATEGORIES`: Pantalla de categorías
- `ERROR`: Errores generales

### Niveles de Log
- `DEBUG`: Información detallada
- `INFO`: Información general
- `WARNING`: Advertencias
- `ERROR`: Errores críticos

## 🎯 Próximos Pasos

1. **Ejecuta la aplicación** con debugging habilitado
2. **Reproduce el problema** siguiendo los pasos
3. **Monitorea los logs** en la Debug Console
4. **Identifica el breakpoint** donde falla
5. **Analiza el call stack** del error
6. **Reporta los resultados** con los logs específicos

## 📱 Acceso a Debug Console

La Debug Console está disponible solo en modo debug y incluye:
- **Pestaña Logs**: Todos los logs con filtros
- **Pestaña Errores**: Solo errores con call stack
- **Pestaña Estadísticas**: Métricas de logs
- **Pestaña Configuración**: Opciones de debug

¡Con este sistema de debugging podrás identificar exactamente dónde y por qué ocurre la excepción!

