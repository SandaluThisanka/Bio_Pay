# Repository Layer

This folder contains data access objects (DAO) and repository interfaces.

## Responsibilities

- Provide CRUD operations for entities
- Handle database queries
- Implement custom query methods
- Manage data persistence

## Structure

- `PaymentRepository.java` - Data access for Payment entities
- `TransactionRepository.java` - Data access for Transaction entities
- `PaymentMethodRepository.java` - Data access for PaymentMethod entities

## Naming Convention

All repositories should follow the naming pattern: `*Repository.java`

Example:
```java
@Repository
public interface PaymentRepository extends JpaRepository<Payment, String> {
    List<Payment> findByUserId(String userId);
    
    @Query("SELECT p FROM Payment p WHERE p.status = :status")
    List<Payment> findByStatus(@Param("status") String status);
}
```
