# ⚡ Guía Completa de Implementación de GetX en Flutter (Actividad No. 4)

Este documento detalla la integración y uso del paquete **GetX** en la aplicación móvil Flutter para la gestión reactiva del estado, inyección de dependencias y navegación sin necesidad de `BuildContext`.

---

## 📌 1. ¿Qué es GetX y por qué se utilizó?

**GetX** es un framework integral para Flutter ultraligero y de alto rendimiento que combina tres pilares fundamentales:
1. **Gestión de Estado Reactivo**: La interfaz gráfica solo redibuja los widgets específicos que cambiaron, mejorando drásticamente el rendimiento y la fluidez.
2. **Inyección de Dependencias**: Permite acceder a controladores y servicios desde cualquier parte de la app sin tener que pasarlos como parámetros por el árbol de widgets.
3. **Gestión de Rutas y UI sin `BuildContext`**: Navegación, diálogos (`Get.dialog`) y notificaciones (`Get.snackbar`) directos y limpios.

---

## 🏗️ 2. Los 3 Pilares de GetX Aplicados en el Proyecto

```mermaid
graph TD
    subgraph GetX ["⚡ Framework GetX"]
        Pilar1["1. Gestión de Estado Reactivo<br/>(GetxController, .obs, Obx)"]
        Pilar2["2. Inyección de Dependencias<br/>(Get.put, Get.find)"]
        Pilar3["3. Navegación y UI sin Context<br/>(Get.to, Get.dialog, Get.snackbar)"]
    end

    Main["main.dart"] -->|Get.put() / GetMaterialApp| Pilar2 & Pilar3
    Controller["persona_controller.dart"] -->|RxList, RxBool (.obs)| Pilar1
    Views["Vistas (ListView, FormView, DetailView)"] -->|Obx(), Get.find(), Get.to()| Pilar1 & Pilar2 & Pilar3
```

---

## 📁 3. Desglose Archivo por Archivo con Código y Explicación

### 🔹 1. [`pubspec.yaml`](file:///c:/Actividad_4/flutter_activity_4/pubspec.yaml) — Dependencia
Se incluyó el paquete oficial de GetX:
```yaml
dependencies:
  flutter:
    sdk: flutter
  get: ^4.7.3 # Dependencia oficial de GetX
  http: ^1.6.0
```

---

### 🔹 2. [`lib/main.dart`](file:///c:/Actividad_4/flutter_activity_4/lib/main.dart) — Inyección Global y Configuración Base
* **`GetMaterialApp`**: Reemplaza al `MaterialApp` tradicional para habilitar la navegación y las alertas de GetX.
* **`Get.put(PersonaController())`**: Inyecta el controlador en memoria como un Singleton desde el inicio de la app.

```dart
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inyección de dependencias global con GetX
  Get.put(PersonaController());
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Reemplazo de MaterialApp por GetMaterialApp
    return GetMaterialApp(
      title: 'CRUD Personas - Flutter & GetX',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xFF0066CC)),
      home: const HomeView(),
    );
  }
}
```

---

### 🔹 3. [`lib/controllers/persona_controller.dart`](file:///c:/Actividad_4/flutter_activity_4/lib/controllers/persona_controller.dart) — Controlador y Reactividad
* **`GetxController`**: Clase base para manejar lógica y ciclo de vida.
* **Variables Observables (`.obs`)**: Al añadir `.obs` a un tipo de dato, este se convierte en reactivo:
  * `final RxList<Persona> personas = <Persona>[].obs;`
  * `final RxBool isLoading = false.obs;`
  * `final RxString errorMessage = ''.obs;`
  * `final RxString searchQuery = ''.obs;`
* **`onInit()`**: Método del ciclo de vida de GetX que se ejecuta al instanciar el controlador, cargando automáticamente las personas desde la API.
* **`Get.snackbar()`**: Muestra notificaciones visuales flotantes de éxito o error.

```dart
class PersonaController extends GetxController {
  final ApiService apiService;

  PersonaController({ApiService? apiService})
      : apiService = apiService ?? ApiService();

  // Variables reactivas (Observables)
  final RxList<Persona> personas = <Persona>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPersonas(); // Carga automática inicial
  }

  // Getter reactivo para el buscador en tiempo real
  List<Persona> get filteredPersonas {
    if (searchQuery.value.trim().isEmpty) return personas;
    final query = searchQuery.value.toLowerCase().trim();
    return personas.where((p) =>
      p.nombre.toLowerCase().contains(query) ||
      p.apellido.toLowerCase().contains(query) ||
      p.identificacion.toLowerCase().contains(query) ||
      p.email.toLowerCase().contains(query)
    ).toList();
  }

  // Operación reactiva: Registrar
  Future<bool> addPersona(Persona persona) async {
    isLoading.value = true;
    try {
      final newPersona = await apiService.createPersona(persona);
      personas.add(newPersona); // Notifica automáticamente a la UI
      
      Get.snackbar(
        'Éxito',
        'Persona ${newPersona.nombreCompleto} registrada correctamente',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
```

---

### 🔹 4. [`lib/views/persona_list_view.dart`](file:///c:/Actividad_4/flutter_activity_4/lib/views/persona_list_view.dart) — UI Reactiva con `Obx`
* **`Get.find<PersonaController>()`**: Localiza el controlador inyectado previamente.
* **`Obx(() => ...)`**: Widget reactivo que escucha cambios en las variables `.obs` y reconstruye únicamente la sección afectada.
* **`Get.to()`**: Navegación hacia la pantalla de detalle o formulario.
* **`Get.dialog()` / `Get.back()`**: Abre el modal de confirmación y lo cierra.

```dart
class PersonaListView extends StatelessWidget {
  const PersonaListView({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Obtener la instancia del controlador
    final PersonaController controller = Get.find<PersonaController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Listado de Personas')),
      body: Column(
        children: [
          // Buscador conectado reactivamente a searchQuery
          TextField(
            onChanged: (val) => controller.searchQuery.value = val,
            decoration: const InputDecoration(hintText: 'Buscar persona...'),
          ),

          // 2. Renderizado reactivo con Obx()
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.personas.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              final list = controller.filteredPersonas;
              if (list.isEmpty) {
                return const Center(child: Text('No hay personas registradas'));
              }

              return ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final persona = list[index];
                  return PersonaCard(
                    persona: persona,
                    // 3. Navegación limpia con Get.to()
                    onTap: () => Get.to(() => PersonaDetailView(persona: persona)),
                    onEdit: () => Get.to(() => PersonaFormView(persona: persona)),
                    onDelete: () => _confirmDelete(context, controller, persona),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  // 4. Modal de confirmación con Get.dialog()
  void _confirmDelete(BuildContext context, PersonaController controller, Persona persona) {
    Get.dialog(
      AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: Text('¿Eliminar a ${persona.nombreCompleto}?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              Get.back(); // Cierra el modal
              if (persona.id != null) await controller.removePersona(persona.id!);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
```

---

### 🔹 5. [`lib/views/persona_form_view.dart`](file:///c:/Actividad_4/flutter_activity_4/lib/views/persona_form_view.dart) — Botón Reactivo y Retorno
* **`Obx()`**: Convierte el botón de guardar en un spinner de carga (`CircularProgressIndicator`) mientras `isLoading.value == true`, deshabilitando envíos dobles.
* **`Get.back()`**: Cierra la pantalla y vuelve al listado automáticamente tras guardar con éxito.

```dart
// Botón con indicador de carga reactivo
Obx(() {
  return ElevatedButton.icon(
    onPressed: controller.isLoading.value ? null : _submitForm,
    icon: controller.isLoading.value
        ? const CircularProgressIndicator(color: Colors.white)
        : const Icon(Icons.save),
    label: Text(controller.isLoading.value ? 'Guardando...' : 'Guardar Persona'),
  );
})
```

---

### 🔹 6. [`lib/views/persona_detail_view.dart`](file:///c:/Actividad_4/flutter_activity_4/lib/views/persona_detail_view.dart) — Reemplazo de Ruta
* **`Get.off()`**: Reemplaza la pantalla actual por la de edición (evita que al presionar "Atrás" se regrese a un detalle desactualizado).

```dart
IconButton(
  icon: const Icon(Icons.edit),
  onPressed: () => Get.off(() => PersonaFormView(persona: persona)),
)
```

---

## 📊 4. Comparación: Flutter Tradicional vs. Flutter con GetX

| Característica | Flutter Tradicional (`setState` / `Navigator`) | Con GetX (Implementado) |
|---|---|---|
| **Gestión de Estado** | `setState()` redibuja toda la vista | `Obx()` redibuja únicamente el widget necesario |
| **Inyección de Dependencias** | Pasar objetos por constructores o `InheritedWidget` | `Get.put()` y `Get.find()` desde cualquier clase |
| **Navegación de Rutas** | `Navigator.of(context).push(MaterialPageRoute(...))` | `Get.to(() => Pantalla())` sin `BuildContext` |
| **Alertas / Snackbars** | Requiere `ScaffoldMessenger.of(context).showSnackBar(...)` | `Get.snackbar('Título', 'Mensaje')` directo |
| **Modales de Diálogo** | `showDialog(context: context, builder: ...)` | `Get.dialog(AlertDialog(...))` |
| **Líneas de Código (Boilerplate)** | Alto código repetitivo | Código limpio, conciso y mantenible |

---

## 🗣️ 5. Guion de Sustentación sobre GetX

> *"Para la gestión de estado y navegación en la aplicación móvil Flutter implementamos **GetX**.*
> 
> *GetX nos permitió resolver tres aspectos clave:*
> 1. *En **`main.dart`**, inyectamos de forma global el controlador `PersonaController` con `Get.put()`, dejándolo disponible en toda la app sin necesidad de pasarlo por parámetros.*
> 2. *En el **controlador**, definimos variables reactivas con `.obs` (`personas.obs`, `isLoading.obs`), las cuales notifican automáticamente a la interfaz cuando cambian.*
> 3. *En las **vistas**, usamos widgets `Obx()` para escuchar esos cambios en tiempo real (por ejemplo, el filtrado instantáneo del buscador o el spinner de carga al guardar), y usamos `Get.to()`, `Get.back()`, `Get.dialog()` y `Get.snackbar()` para una navegación y retroalimentación fluida sin depender de `BuildContext`."*

---

## 💡 6. Preguntas Frecuentes del Evaluador sobre GetX

* **¿Qué diferencia hay entre una variable normal y una variable `.obs`?**
  > *Respuesta:* *"Una variable `.obs` es un tipo de dato reactivo (Observable) de GetX. Cuando su valor cambia, GetX notifica automáticamente a todos los widgets envueltos en un `Obx()` para que se reconstruyan de forma eficiente."*

* **¿Por qué usar `Get.put()` en `main.dart` y `Get.find()` en las vistas?**
  > *Respuesta:* *"Porque `Get.put()` registra e inicializa la instancia del controlador en el contenedor de dependencias (Singleton), y `Get.find()` permite recuperarla en cualquier vista sin tener que recrear el objeto ni pasarlo por constructor."*

* **¿Por qué `Get.to()` o `Get.snackbar()` son más cómodos que los métodos nativos de Flutter?**
  > *Respuesta:* *"Porque no requieren el `BuildContext`. Esto desacopla la navegación y los mensajes de la jerarquía visual del widget, permitiendo incluso lanzar notificaciones desde el propio controlador."*
