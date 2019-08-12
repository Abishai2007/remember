import 'collection.dart';
import 'entity.dart';
import 'user.dart';

class Verse extends Entity {
  String reference, source, topic, passage;
  DateTime committedOn, reviewedOn, dueOn;
  int level;
  Collection collection;
  User user;
  List<String> labels; // transient

  Verse({this.reference,
    this.source,
    this.topic,
    this.passage,
    this.committedOn,
    this.reviewedOn,
    this.dueOn,
    this.level,
    this.collection,
    this.user,
    id,
    timestamp,
    isDeleted}) {
    this.id = id;
    this.timestamp = timestamp;
    this.isDeleted = isDeleted;
  }

  @override
  Verse.fromDatabaseJson(Map<String, dynamic> data) : super.fromDatabaseJson(data) {
    //This will be used to convert JSON objects that
    //are coming from querying the database and converting
    //it into a Verse object
    reference = data['reference'];
    source = data['source'];
    topic = data['topic'];
    passage = data['passage'];
    committedOn = data['committed'];
    reviewedOn = data['review'];
    dueOn = data['due'];
    level = data['level'];
    collection = data['collection_id'];
    user = data['user_id'];
  }

  @override
  Map<String, dynamic> toDatabaseJson() =>
      {
        //This will be used to convert Verse objects that
        //are to be stored into the database in a form of JSON
        "reference": this.reference,
        "source": this.source,
        "topic": this.reference,
        "passage": this.passage,
        "committed": this.committedOn,
        "review": this.reviewedOn,
        "due": this.dueOn,
        "level": this.level,
        "collection_id": this.collection.id,
        "user_id": this.user.id,
        ...super.toDatabaseJson()
      };
}
