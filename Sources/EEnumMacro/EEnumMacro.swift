// The Swift Programming Language
// https://docs.swift.org/swift-book

/// enum の各ケースに対して `isX: Bool` 形式の computed property を自動生成するマクロ
@attached(member, names: arbitrary)
public macro EnumCase() = #externalMacro(module: "EEnumMacroMacros", type: "EnumCaseMacro")

/// associated value を持つケースに対して Optional の computed property を自動生成するマクロ
@attached(member, names: arbitrary)
public macro EnumValue() = #externalMacro(module: "EEnumMacroMacros", type: "EnumValueMacro")
