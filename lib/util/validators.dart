String validatorNotEmpty(value) {
  if (value.isEmpty) {
    return 'Please enter some text'; // todo: i18n
  }
  return null;
}