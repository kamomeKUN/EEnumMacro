import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import XCTest

#if canImport(EEnumMacroMacros)
import EEnumMacroMacros

private let enumValueTestMacros: [String: Macro.Type] = [
    "EnumValue": EnumValueMacro.self,
]
#endif

final class EnumValueTests: XCTestCase {

    func testEnumValueWithMixedCases_shouldGeneratePropertiesOnlyForAssociatedValueCases() throws {
        #if canImport(EEnumMacroMacros)
        assertMacroExpansion(
            """
            @EnumValue
            enum UiState {
                case loading
                case success(data: String)
                case error(errorCode: Int, message: String)
            }
            """,
            expandedSource: """
            enum UiState {
                case loading
                case success(data: String)
                case error(errorCode: Int, message: String)

                var successData: String? {
                    guard case .success(let data) = self else {
                        return nil
                    }
                    return data
                }

                var errorErrorCode: Int? {
                    guard case .error(let errorCode, _) = self else {
                        return nil
                    }
                    return errorCode
                }

                var errorMessage: String? {
                    guard case .error(_, let message) = self else {
                        return nil
                    }
                    return message
                }
            }
            """,
            macros: enumValueTestMacros
        )
        #else
        throw XCTSkip("macros are only supported when running tests for the host platform")
        #endif
    }

    func testEnumValueWithUnlabeledAssociatedValues_shouldUseOnlyCaseName() throws {
        #if canImport(EEnumMacroMacros)
        assertMacroExpansion(
            """
            @EnumValue
            enum Result {
                case success(String)
                case failure(_ error: String)
            }
            """,
            expandedSource: """
            enum Result {
                case success(String)
                case failure(_ error: String)

                var success: String? {
                    guard case .success(let value) = self else {
                        return nil
                    }
                    return value
                }

                var failure: String? {
                    guard case .failure(let error) = self else {
                        return nil
                    }
                    return error
                }
            }
            """,
            macros: enumValueTestMacros
        )
        #else
        throw XCTSkip("macros are only supported when running tests for the host platform")
        #endif
    }

    func testEnumValueOnNonEnum_shouldEmitError() throws {
        #if canImport(EEnumMacroMacros)
        assertMacroExpansion(
            """
            @EnumValue
            struct UiState {
                var loading: Bool = false
            }
            """,
            expandedSource: """
            struct UiState {
                var loading: Bool = false
            }
            """,
            diagnostics: [
                DiagnosticSpec(message: "@EnumValue can only be used with enum", line: 1, column: 1)
            ],
            macros: enumValueTestMacros
        )
        #else
        throw XCTSkip("macros are only supported when running tests for the host platform")
        #endif
    }
}
