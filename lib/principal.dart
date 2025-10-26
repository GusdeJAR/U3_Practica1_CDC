import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:u3_ejercicio2_tablasconforanea/basedatosforaneas.dart';
import 'package:u3_ejercicio2_tablasconforanea/cita.dart';
import 'package:u3_ejercicio2_tablasconforanea/persona.dart';

class App02T extends StatefulWidget {
  const App02T({super.key});

  @override
  State<App02T> createState() => _App02TState();
}

class _App02TState extends State<App02T> with SingleTickerProviderStateMixin {
  // Controladores para formularios
  final idpersona = TextEditingController();
  final nombre = TextEditingController();
  final telefono = TextEditingController();
  final idcita = TextEditingController();
  final anotaciones = TextEditingController();

  // Listas de datos
  List<Persona> datos1 = [];
  List<Cita> datos2 = [];
  List<String> persona = [];
  final List<String> lugar = [
    "Arboleda", "Cristal", "El Rancho del Abuelo", "El Sinaí", "Haus", "Iyari",
    "La Higuera", "La Muralla", "Las Marías", "Las Princesas", "Las Vegas",
    "Los Naranjos", "Maralí", "Ohana", "San Sara"
  ];

  // Variables de estado para los formularios
  String? itemSeleccionadoL;
  String? itemSeleccionadoP;
  int? idPersonaReal;
  String fecha = DateFormat('dd/MM/yyyy').format(DateTime.now());
  late DateTime _diaSeleccionado = DateTime.now();
  late DateTime _diaMarcado = DateTime.now();
  TimeOfDay _horaSeleccionada = TimeOfDay.now();

  String titulo = "App02: Reserva de eventos";

  @override
  void initState() {
    super.initState();
    actualizarLista();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void actualizarLista() async {
    List<Persona> temp1 = await DB.mostrarTodosPersona();
    List<Cita> temp2 = await DB.mostrarTodosCita();
    List<String> personaFormateada = temp1.map((p) {
      return "${p.idpersona}) ${p.nombre}";
    }).toList();

    if (itemSeleccionadoP != null && !personaFormateada.contains(itemSeleccionadoP)) {
      itemSeleccionadoP = null;
      idPersonaReal = null;
    }

    setState(() {
      datos1 = temp1;
      datos2 = temp2;
      persona = personaFormateada;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool deshabilitarTabsDeCitas = datos1.isEmpty;
    return DefaultTabController(
      length: 5,
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              title: Text(titulo),
              centerTitle: true,
              backgroundColor: Colors.cyan,
              bottom: TabBar(
                isScrollable: true,
                tabs: [
                  Tab(icon: Icon(Icons.person_search), text: "Detalle Persona"),
                  Tab(icon: Icon(Icons.person), text: "Formulario Persona"),
                  Tab(
                      icon: Icon(Icons.calendar_month, color: deshabilitarTabsDeCitas ? Colors.grey : null),
                      child: Text("Detalle Cita", style: TextStyle(color: deshabilitarTabsDeCitas ? Colors.grey : null))),
                  Tab(
                      icon: Icon(Icons.calendar_today, color: deshabilitarTabsDeCitas ? Colors.grey : null),
                      child: Text("Vista Cita", style: TextStyle(color: deshabilitarTabsDeCitas ? Colors.grey : null))),
                  Tab(
                      icon: Icon(Icons.app_registration, color: deshabilitarTabsDeCitas ? Colors.grey : null),
                      child: Text("Formulario Cita", style: TextStyle(color: deshabilitarTabsDeCitas ? Colors.grey : null))),
                ],
                onTap: (index) {
                  if (deshabilitarTabsDeCitas && index > 1) {

                    final controller = DefaultTabController.of(context);
                    controller.index = controller.previousIndex > 1 ? 1 : controller.previousIndex;
                  }
                },
              ),
            ),
            body: TabBarView(
              physics: deshabilitarTabsDeCitas ? NeverScrollableScrollPhysics() : null,
              children: [
                detallePersona(),
                formularioP(),
                detalleCita(),
                vistaCita(),
                formularioC(),
              ],
            ),
          );
        }
      ),
    );
  }

  // --- WIDGETS PERSONA ---

  Widget detallePersona() {
    if (datos1.isEmpty) {
      return Center(
        child: Text("No hay personas registradas.", style: TextStyle(fontSize: 18, color: Colors.grey)),
      );
    }
    return ListView.builder(
      itemCount: datos1.length,
      itemBuilder: (context, contador) {
        final registroPersona = datos1[contador];
        return ListTile(
          title: Text(registroPersona.nombre),
          subtitle: Text(registroPersona.telefono),
          leading: CircleAvatar(child: Text(registroPersona.idpersona.toString())),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(Icons.edit, color: Colors.blue),
                onPressed: () {
                  setState(() {
                    titulo = "Editar persona";
                    idpersona.text = registroPersona.idpersona.toString();
                    nombre.text = registroPersona.nombre;
                    telefono.text = registroPersona.telefono;
                    DefaultTabController.of(context).animateTo(1);
                  });
                },
              ),
              IconButton(
                icon:  Icon(Icons.delete, color: Colors.red),
                onPressed: () => _eliminarPersona(registroPersona.idpersona),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget formularioP() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.0),
      child: Column(
        children: [
          Text("ID: ${idpersona.text}"),
          TextField(controller: nombre, decoration: InputDecoration(labelText: "Nombre:")),
          TextField(
            controller: telefono,
            decoration: InputDecoration(labelText: "Teléfono:"),
            keyboardType: TextInputType.phone,
            maxLength: 10,
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              if (idpersona.text.isEmpty) {
                _insertarPersona();

              } else {
                _actualizarPersona();
              }
            },
            child: Text(idpersona.text.isEmpty ? 'Insertar' : 'Actualizar'),
          ),
          if (idpersona.text.isNotEmpty)
            TextButton(
              onPressed: _limpiarFormularioPersona,
              child: Text("Cancelar"),
            ),
        ],
      ),
    );
  }

  // --- WIDGETS CITA ---

  Widget detalleCita() {
    if (datos2.isEmpty) {
      return Center(
        child: Text("No hay citas registradas.", style: TextStyle(fontSize: 18, color: Colors.grey)),
      );
    }
    return ListView.builder(
      itemCount: datos2.length,
      itemBuilder: (context, contador) {
        final cita = datos2[contador];
        String nombrePersona = "Persona no encontrada";
        try {
          final personaEncontrada = datos1.firstWhere((p) => p.idpersona == cita.idpersona);
          nombrePersona = personaEncontrada.nombre;
        } catch (e) {
        }
        return ListTile(
          leading: CircleAvatar(child: Text(cita.idcita.toString())),
          title: Text("Lugar: ${cita.lugar}"),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Fecha: ${cita.fecha} - Hora: ${cita.hora}"),
              SizedBox(height: 4),
              Text("Persona: $nombrePersona",
                  style: TextStyle(
                      fontWeight: FontWeight.bold
                  )
              ),
              if (cita.anotaciones.isNotEmpty) ...[
                SizedBox(height: 4),
                Text("Notas: ${cita.anotaciones}",
                    overflow: TextOverflow.ellipsis),
              ]
            ],
          ),
          isThreeLine: true,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon:  Icon(Icons.edit, color: Colors.blue),
                onPressed: () { _navegarParaEditarCita(cita);
                  DefaultTabController.of(context).animateTo(4);
                },
              ),
              IconButton(
                icon:  Icon(Icons.delete, color: Colors.red),
                onPressed: () => _eliminarCita(cita.idcita),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget formularioC() {
    return Padding(
      padding: EdgeInsets.all(16.0),
      child: ListView(
        children: [
          Text("ID: ${idcita.text}",
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 18
              )
          ),
          SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: itemSeleccionadoL,
            hint: Text("Seleccione un lugar"),
            items: lugar.map((n) {
              return DropdownMenuItem(value: n, child: Text(n));
            }).toList(),
            onChanged: (String? x) {
              if (x != null) setState(() => itemSeleccionadoL = x);
            },
          ),
          SizedBox(height: 12),
          Text("Fecha seleccionada: $fecha",
              textAlign: TextAlign.center
          ),
          ElevatedButton(
            onPressed: () => _mostrarDialogoDeFecha(context),
            child: Text("Seleccionar fecha"),
          ),
          SizedBox(height: 12),
          Text("Hora seleccionada: ${_horaSeleccionada.format(context)}",
              textAlign: TextAlign.center
          ),
          ElevatedButton(
            onPressed: () => _mostrarSelectorDeHora(context),
            child: Text("Seleccionar hora"),
          ),
          SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: itemSeleccionadoP,
            hint: Text("Seleccione una persona"),
            items: persona.map((personaFormateada) {
              return DropdownMenuItem<String>(value: personaFormateada, child: Text(personaFormateada));
            }).toList(),
            onChanged: (String? nuevoValorSeleccionado) {
              if (nuevoValorSeleccionado != null) {
                setState(() {
                  itemSeleccionadoP = nuevoValorSeleccionado;
                  try {
                    idPersonaReal = int.parse(nuevoValorSeleccionado.split(')').first);
                  } catch (e) {
                    idPersonaReal = null;
                  }
                });
              }
            },
          ),
          SizedBox(height: 8),
          TextField(
            controller: anotaciones,
            decoration: InputDecoration(
                labelText: "Anotaciones:",
                border: OutlineInputBorder()
            ),
            maxLines: 3,
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              if (idcita.text.isEmpty) {
                _insertarCita();
              } else {
                _actualizarCita();
              }
            },
            child: Text(idcita.text.isEmpty ? 'Insertar Cita' : 'Actualizar Cita'),
          ),
          if (idcita.text.isNotEmpty)
            TextButton(
              onPressed: _limpiarFormularioCita,
              child: Text("Cancelar"),
            ),
        ],
      ),
    );
  }

  Widget vistaCita() {
    final String fechaDeHoy = DateFormat('dd/MM/yyyy').format(DateTime.now());


    final List<Cita> citasDeHoy = datos2.where((cita) => cita.fecha == fechaDeHoy).toList();
    final List<Cita> citasProximas = datos2.where((cita) => cita.fecha != fechaDeHoy).toList();

    try {
      final DateFormat formatter = DateFormat('dd/MM/yyyy');
      citasProximas.sort((a, b) => formatter.parse(a.fecha).compareTo(formatter.parse(b.fecha)));
    } catch (e) {

      print("Error al ordenar fechas: $e");
    }


    if (datos2.isEmpty) {
      return Center(
        child: Text(
          "No tienes ninguna cita registrada.",
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    }

    return ListView(
      children: [
        if (citasDeHoy.isNotEmpty) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Text(
              "Citas de hoy",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
            ),
          ),

          ...citasDeHoy.map((cita) => _buildCitaListItem(cita)).toList(),
          Divider(thickness: 2, height: 30),
        ],

        if (citasProximas.isNotEmpty) ...[
           Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Text(
              "Próximas citas",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54),
            ),
          ),
          ...citasProximas.map((cita) => _buildCitaListItem(cita)).toList(),
        ],

        if (citasDeHoy.isNotEmpty && citasProximas.isEmpty)
           Padding(
            padding: EdgeInsets.all(32.0),
            child: Center(
              child: Text(
                "No hay más citas próximas.",
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCitaListItem(Cita cita) {
    String nombrePersona = "Persona no encontrada";
    try {
      final personaEncontrada = datos1.firstWhere((p) => p.idpersona == cita.idpersona);
      nombrePersona = personaEncontrada.nombre;
    } catch (e) {

    }
    return ListTile(
      leading: CircleAvatar(
        child: Text(cita.idcita.toString()),
      ),
      title: Text("Lugar: ${cita.lugar}"),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Fecha: ${cita.fecha} - Hora: ${cita.hora}"),
           SizedBox(height: 4),
          Text("Persona: $nombrePersona", style:  TextStyle(fontWeight: FontWeight.bold)),
          if (cita.anotaciones.isNotEmpty) ...[
             SizedBox(height: 4),
            Text(
              "Notas: ${cita.anotaciones}",
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ]
        ],
      ),
      isThreeLine: true,
    );
  }


  // --- LÓGICA PERSONA ---

  void _limpiarFormularioPersona() {
    setState(() {
      titulo = "App02: Reserva de eventos";
      idpersona.clear();
      nombre.clear();
      telefono.clear();
    });
  }

  void _insertarPersona() {
    if (nombre.text.isEmpty || telefono.text.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Nombre y teléfono (10 dígitos) son obligatorios.")
       )
      );
      return;
    }
    Persona p = Persona(nombre: nombre.text, telefono: telefono.text);
    DB.insertarPersona(p).then((respuesta) {
      if (respuesta > 0) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Persona insertada")
         )
        );
        _limpiarFormularioPersona();
        actualizarLista();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Error al insertar")
         )
        );
      }
    });
  }

  void _actualizarPersona() {
    if (nombre.text.isEmpty || telefono.text.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Nombre y teléfono (10 dígitos) son obligatorios.")
       )
      );
      return;
    }
    Persona p = Persona(idpersona: int.parse(idpersona.text), nombre: nombre.text, telefono: telefono.text);
    DB.actualizarPersona(p).then((respuesta) {
      if (respuesta > 0) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Persona actualizada")
         )
        );
        _limpiarFormularioPersona();
        actualizarLista();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Error al actualizar")
         )
        );
      }
    });
  }

  void _eliminarPersona(int? idPersona) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title:  Text("Confirmación"),
          content:  Text("¿Eliminar esta persona? También se eliminarán sus citas asociadas."),
          actions: <Widget>[
            TextButton(
              child:  Text("Sí"),
              onPressed: () {
                Navigator.of(context).pop();
                DB.eliminarPersona(idPersona).then((_) {
                  actualizarLista();
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text("Se eliminó a la persona")
                   )
                  );
                });
              },
            ),
            TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text("Cancelar")
            ),
          ],
        );
      },
    );
  }

  // --- LÓGICA CITA ---

  void _limpiarFormularioCita() {
    setState(() {
      titulo = "App02: Reserva de eventos";
      idcita.clear();
      itemSeleccionadoL = null;
      itemSeleccionadoP = null;
      idPersonaReal = null;
      anotaciones.clear();
      fecha = DateFormat('dd/MM/yyyy').format(DateTime.now());
      _horaSeleccionada = TimeOfDay.now();
      _diaSeleccionado = DateTime.now();
    });
  }

  void _insertarCita() {
    if (itemSeleccionadoL == null || idPersonaReal == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Lugar y Persona son obligatorios.")
       )
      );
      return;
    }
    Cita c = Cita(
      lugar: itemSeleccionadoL!,
      fecha: fecha,
      hora: '${_horaSeleccionada.hour.toString().padLeft(2, '0')}:${_horaSeleccionada.minute.toString().padLeft(2, '0')}',
      anotaciones: anotaciones.text,
      idpersona: idPersonaReal!,
    );
    DB.insertarCita(c).then((respuesta) {
      if (respuesta > 0) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Cita insertada")
         )
        );
        _limpiarFormularioCita();
        actualizarLista();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Error al insertar cita")
         )
        );
      }
    });
  }

  void _actualizarCita() {
    if (itemSeleccionadoL == null || idPersonaReal == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Lugar y Persona son obligatorios.")
       )
      );
      return;
    }
    Cita c = Cita(
      idcita: int.parse(idcita.text),
      lugar: itemSeleccionadoL!,
      fecha: fecha,
      hora: '${_horaSeleccionada.hour.toString().padLeft(2, '0')}:${_horaSeleccionada.minute.toString().padLeft(2, '0')}',
      anotaciones: anotaciones.text,
      idpersona: idPersonaReal!,
    );
    DB.actualizarCita(c).then((respuesta) {
      if (respuesta > 0) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Cita actualizada")
         )
        );
        _limpiarFormularioCita();
        actualizarLista();
        DefaultTabController.of(context).animateTo(2);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Error al actualizar cita")
        )
        );
      }
    });
  }

  void _navegarParaEditarCita(Cita cita) {
    String? personaFormateadaParaDropdown;
    try {
      final personaDeLaCita = datos1.firstWhere((p) => p.idpersona == cita.idpersona);
      personaFormateadaParaDropdown = "${personaDeLaCita.idpersona}) ${personaDeLaCita.nombre}";
    } catch (e) {
      personaFormateadaParaDropdown = null;
    }

    setState(() {
      titulo = "Editar Cita";
      idcita.text = cita.idcita.toString();
      itemSeleccionadoL = cita.lugar;
      fecha = cita.fecha;
      try {

        final parts = cita.hora.split(':');
        final int hour = int.parse(parts[0]);
        final int minute = int.parse(parts[1]);
        _horaSeleccionada = TimeOfDay(hour: hour, minute: minute);
      } catch (e) {
        _horaSeleccionada = TimeOfDay.now();
      }
      anotaciones.text = cita.anotaciones;
      itemSeleccionadoP = personaFormateadaParaDropdown;
      idPersonaReal = cita.idpersona;
    });
  }

  void _eliminarCita(int? idCita) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Confirmación"),
          content: Text("¿Estás seguro de que quieres eliminar esta cita?"),
          actions: <Widget>[
            TextButton(
              child: Text("Sí"),
              onPressed: () {
                Navigator.of(context).pop();
                DB.eliminarCita(idCita).then((_) {
                  actualizarLista();
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text("Se eliminó la cita")
                   )
                  );
                  _limpiarFormularioCita();
                });
              },
            ),
            TextButton(
                onPressed: () => Navigator.of(context).pop(),
              child: Text("Cancelar")
            ),
          ],
        );
      },
    );
  }

  // --- WIDGETS DE DIÁLOGO ---

  void _mostrarDialogoDeFecha(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setStateDialog) {
            return AlertDialog(
              title: Text("Selecciona una Fecha"),
              contentPadding: EdgeInsets.all(0),
              content: SizedBox(
                height: 400,
                width: 350,
                child: TableCalendar(
                  locale: 'es_ES',
                  focusedDay: _diaSeleccionado,
                  firstDay: DateTime.now(),
                  lastDay: DateTime.utc(2025, 12, 31),
                  headerStyle: HeaderStyle(
                      titleCentered: true, formatButtonVisible: false),

                  selectedDayPredicate: (dia) {
                    return isSameDay(_diaSeleccionado, dia);
                  },

                  onDaySelected: (diaSeleccionado, diaMarcado) {
                    _diaSeleccionado = diaSeleccionado;
                    fecha = DateFormat('dd/MM/yyyy').format(_diaSeleccionado);

                    setStateDialog(() {

                    });
                    setState(() {});
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('OK'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _mostrarSelectorDeHora(BuildContext context) async {
    final TimeOfDay? horaElegida = await showTimePicker(
      context: context,
      initialTime: _horaSeleccionada,
    );
    if (horaElegida != null) {
      setState(() => _horaSeleccionada = horaElegida);
    }
  }

}
