# EEnumMacro

enumを拡張するSwiftマクロ集。

## マクロ一覧

### `@EnumCase`

各ケースに対して `isX: Bool` 形式のプロパティを自動生成します。

```swift
@EnumCase
enum UiState {
    case loading
    case success(data: String)
    case error(message: String)
}

// 自動生成されるプロパティ
state.isLoading  // Bool
state.isSuccess  // Bool
state.isError    // Bool
```

### `@EnumValue`

associated value を持つケースに対して、値を Optional で取得できるプロパティを自動生成します。

```swift
@EnumValue
enum UiState {
    case loading
    case success(data: String)
    case error(code: Int, message: String)
}

// 自動生成されるプロパティ
state.successData     // String?
state.errorCode       // Int?
state.errorMessage    // String?
```

## インストール

`https://github.com/kamomeKUN/EEnumMacro` を Swift Package Manager で追加します。

## 動作環境

- Swift 6.0+
- macOS 13+ / iOS 13+ / tvOS 13+ / watchOS 6+ / macCatalyst 13+

## ライセンス

MIT
