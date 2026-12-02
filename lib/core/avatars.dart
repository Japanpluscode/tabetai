/// Built-in avatars. The stored value is the key (users/{uid}.avatar).
const avatarKeys = ['a1', 'a2', 'a3', 'a4', 'a5', 'a6', 'a7', 'a8'];
const _emoji = {'a1': '🍣', 'a2': '🍜', 'a3': '🍙', 'a4': '🍱', 'a5': '🍛', 'a6': '🍡', 'a7': '🥟', 'a8': '🍵'};

/// Emoji for [key], or null when none is chosen (the UI then shows the name initial).
String? avatarEmoji(String key) => _emoji[key];
