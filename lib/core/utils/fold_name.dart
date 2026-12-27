/// Makes the same name typed on different keyboards compare equal.
String foldName(String name) => name
    .replaceAll('ي', 'ی')
    .replaceAll('ك', 'ک')
    .replaceAll(RegExp(r'[\s\u200c-\u200f]'), '');
