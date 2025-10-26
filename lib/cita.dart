class Cita{
  int? idcita, idpersona;
  String lugar, fecha, hora, anotaciones;

  Cita({
     this.idcita,
    required this.lugar,
    required this.fecha,
    required this.hora,
    required this.anotaciones,
     this.idpersona
  });
  Map<String, dynamic> toJSON(){
    final map = <String, dynamic>{
      'LUGAR': lugar,
      'FECHA': fecha,
      'HORA': hora,
      'ANOTACIONES': anotaciones,
      'IDPERSONA': idpersona,
    };
    if (idcita != null) {
      map['IDCITA'] = idcita;
    }
    return map;
  }
}