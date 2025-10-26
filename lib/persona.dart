class Persona {
  int? idpersona;
  String nombre, telefono;

  Persona({
    this.idpersona,
    required this.nombre,
    required this.telefono
  });

  Map<String, dynamic> toJSON() {
    final map = <String, dynamic>{
      'NOMBRE': nombre,
      'TELEFONO': telefono,
    };
    if (idpersona != null) {
      map['IDPERSONA'] = idpersona;
    }
    return map;
  }
}