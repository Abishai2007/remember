class Verse {
  int id;
  String reference;
  String passage;
  //isDone used to mark what Todo item is completed
  bool isDone = false;
  //When using curly braces { } we note dart that
  //the parameters are optional
  Verse({this.id, this.reference, this.passage, this.isDone = false});
  factory Verse.fromDatabaseJson(Map<String, dynamic> data) => Verse(
    //This will be used to convert JSON objects that
    //are coming from querying the database and converting
    //it into a Verse object
    id: data['id'],
    reference: data['reference'],
    passage: data['passage'],
    //Since sqlite doesn't have boolean type for true/false
    //we will 0 to denote that it is false
    //and 1 for true
    isDone: data['is_done'] == 0 ? false : true,
  );
  Map<String, dynamic> toDatabaseJson() => {
    //This will be used to convert Verse objects that
    //are to be stored into the database in a form of JSON
    "id": this.id,
    "reference": this.reference,
    "passage": this.passage,
    "is_done": this.isDone == false ? 0 : 1,
  };
}