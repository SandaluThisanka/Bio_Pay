# Model/Entity Layer

This folder contains JPA entity classes that map to database tables.

## Responsibilities

- Define database entity models
- Map to database tables using JPA annotations
- Define relationships between entities
- Handle database constraints and validations

## Structure

- `Payment.java` - Payment entity
- `Transaction.java` - Transaction entity
- `PaymentMethod.java` - Payment method entity
- `User.java` - User entity

## Naming Convention

All entities should follow the naming pattern: `*Entity.java` or just `*.java` (capitalized)

Example:
```java
@Entity
@Table(name = "payments")
public class Payment {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private String id;
    
    @Column(name = "amount", nullable = false)
    private BigDecimal amount;
}
```
