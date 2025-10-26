import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:u3_ejercicio2_tablasconforanea/cita.dart';
import 'package:u3_ejercicio2_tablasconforanea/persona.dart';
class DB {

  static Future<Database> _conectarDB() async {
    return openDatabase(
        join(await getDatabasesPath(),"ejercicio2_1.db"),
    version: 1,
    onConfigure: (db){ //Aquí va a verificar las llaves foráneas entre tablas indicando la configuración.
         return db.execute("PRAGMA foreign_keys = ON");
    },
      onCreate: (db,version) async { //Hacer que el evento sea async para que se ejecuten las instrucciones
          await db.execute("CREATE TABLE PERSONA(IDPERSONA INTEGER PRIMARY KEY AUTOINCREMENT, NOMBRE TEXT NOT NULL, TELEFONO TEXT)");
          await db.execute("CREATE TABLE CITA(IDCITA INTEGER PRIMARY KEY AUTOINCREMENT, LUGAR TEXT, FECHA TEXT, HORA TEXT, ANOTACIONES TEXT, IDPERSONA INTEGER, FOREIGN KEY (IDPERSONA) REFERENCES PERSONA(IDPERSONA) ON DELETE CASCADE ON UPDATE CASCADE)");
      }
    );
  }

  static Future <int> insertarPersona(Persona p) async {
    Database db = await _conectarDB();
    return db.insert("PERSONA", p.toJSON());
  }

  static Future <int> insertarCita(Cita c) async {
    Database db = await _conectarDB();
    return db.insert("CITA", c.toJSON());
  }

  static Future <int> actualizarPersona(Persona p) async {
    Database db = await _conectarDB();
    return db.update("PERSONA", p.toJSON(), where: "IDPERSONA=?",
    whereArgs: [p.idpersona]
    );
  }

  static Future <int> actualizarCita(Cita c) async {
    Database db = await _conectarDB();
    return db.update("CITA", c.toJSON(), where: "IDCITA=?",
        whereArgs: [c.idcita]
    );
  }

  static Future <int> eliminarPersona(int? id) async {
    Database db = await _conectarDB();
    return db.delete("PERSONA", where: "IDPERSONA=?",
    whereArgs: [id]);
  }

  static Future <int> eliminarCita(int? id) async {
    Database db = await _conectarDB();
    return db.delete("CITA", where: "IDCITA=?",
        whereArgs: [id]);
  }

  static Future<List<Persona>> mostrarTodosPersona() async{
    Database db=await _conectarDB();
    List<Map<String, dynamic>> temp=await db.query("PERSONA");
    return List.generate(temp.length,
            (contador){
          return Persona(
            idpersona: temp[contador]["IDPERSONA"],
            nombre: temp[contador]["NOMBRE"],
            telefono: temp[contador]["TELEFONO"]
          );
        });
  }

  static Future<List<Cita>> mostrarTodosCita() async{
    Database db=await _conectarDB();
    List<Map<String, dynamic>> temp=await db.query("CITA");
    return List.generate(temp.length,
            (contador){
          return Cita(
              idcita: temp[contador]["IDCITA"],
              lugar: temp[contador]["LUGAR"],
              fecha: temp[contador]["FECHA"],
              hora: temp[contador]["HORA"],
              anotaciones: temp[contador]["ANOTACIONES"],
              idpersona: temp[contador]["IDPERSONA"]
          );
        });
  }

}