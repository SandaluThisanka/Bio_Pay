# Utility/Helper Layer

This folder contains utility classes and helper methods.

## Responsibilities

- Provide common utility functions
- Handle string formatting and conversions
- Generate unique identifiers
- Date/time utilities
- Logging helpers

## Structure

- `PaymentUtils.java` - Payment-related utility methods
- `DateUtils.java` - Date and time utilities
- `ValidationUtils.java` - Validation helper methods
- `JsonUtils.java` - JSON parsing and conversion utilities

## Naming Convention

All utilities should follow the naming pattern: `*Utils.java`

Example:
```java
public class PaymentUtils {
    public static String generatePaymentId() {
        return UUID.randomUUID().toString();
    }
    
    public static boolean isValidAmount(BigDecimal amount) {
        return amount != null && amount.compareTo(BigDecimal.ZERO) > 0;
    }
}
```
