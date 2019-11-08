import 'dart:math';

import 'package:remem_me/util/const.dart';
import 'package:remem_me/util/date.dart';

import 'entity.dart';

class Verse extends Entity {
  String reference, source, topic, passage, image;
  DateTime committedOn, recalledOn, dueOn;
  int level, collectionId;
  List<String> labels; // transient

  Verse(
      {this.reference,
      this.source,
      this.topic,
      this.passage,
      this.image,
      this.committedOn,
      this.recalledOn,
      this.dueOn,
      this.level,
      this.collectionId,
      id,
      timestamp,
      isDeleted}) {
    this.id = id;
    this.timestamp = timestamp;
    this.isDeleted = isDeleted;
  }

  @override
  Verse.fromDatabaseJson(Map<String, dynamic> data)
      : super.fromDatabaseJson(data) {
    //This will be used to convert JSON objects that
    //are coming from querying the database and converting
    //it into a Verse object
    reference = data['reference'];
    source = data['source'];
    topic = data['topic'];
    passage = data['passage'];
    image = data['image'];
    if (data['committed_on'] != null)
      committedOn = DateTime.fromMillisecondsSinceEpoch(data['committed_on']);
    if (data['recalled_on'] != null)
      recalledOn = DateTime.fromMillisecondsSinceEpoch(data['recalled_on']);
    if (data['due_on'] != null)
      dueOn = DateTime.fromMillisecondsSinceEpoch(data['due_on']);
    level = data['level'];
    collectionId = data['collection_id'];
  }

  @override
  Map<String, dynamic> toDatabaseJson({int timestamp}) => {
        //This will be used to convert Verse objects that
        //are to be stored into the database in a form of JSON
        "reference": this.reference,
        "source": this.source,
        "topic": this.topic,
        "passage": this.passage,
        "image": this.image,
        "committed_on": this.committedOn?.millisecondsSinceEpoch,
        "recalled_on": this.recalledOn?.millisecondsSinceEpoch,
        "due_on": this.dueOn?.millisecondsSinceEpoch,
        "level": this.level,
        "collection_id": this.collectionId,
        ...super.toDatabaseJson(timestamp: timestamp)
      };

  void recall() {
    final DateTime now = DateTime.now();
    int limit = MAX_INT;
    double frequency = 2.0;
    int offset = min(limit, pow(frequency, level).round() * MS_PER_DAY);
    recalledOn = now;
    dueOn = DateTime.fromMillisecondsSinceEpoch(
        now.millisecondsSinceEpoch + offset);
    level++;
  }

  void restart() {
    final DateTime now = DateTime.now();
    dueOn = now;
    level = 0;
  }

  void commit() {
    committedOn = DateTime.now();
    dueOn = committedOn;
    level = 0;
  }

  void moveToDue() {
    dueOn = DateTime.now();
  }

  void moveToNew() {
    committedOn = null;
    dueOn = null;
    level = null;
  }

  bool isRecalledToday() {
    return recalledOn != null &&
        DateUtil.toDate(recalledOn).isAtSameMomentAs(DateUtil.today());
  }
}
