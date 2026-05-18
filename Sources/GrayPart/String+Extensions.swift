
import Foundation

public extension String {
    func decodeFromASCII() -> String {
        var result = ""
        var firstChar = startIndex
        
        while firstChar < endIndex {
            if self[firstChar] == "%" {
                let nextIndex = index(firstChar, offsetBy: 3)
                let hexCode = String(self[index(firstChar, offsetBy: 1)..<nextIndex])
                
                if let scalarValue = UInt32(hexCode, radix: 16),
                   let scalar = UnicodeScalar(scalarValue) {
                    result.append(Character(scalar))
                }
                
                firstChar = nextIndex
            } else {
                result.append(self[firstChar])
                firstChar = index(firstChar, offsetBy: 1)
            }
        }
        
        return result
    }
}
