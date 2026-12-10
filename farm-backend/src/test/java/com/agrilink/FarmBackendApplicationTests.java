package com.agrilink;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.agrilink.auth.api.LoginRequest;
import com.agrilink.auth.api.PersonalDetailsRequest;
import com.agrilink.auth.api.RegisterRequest;
import com.agrilink.auth.domain.Role;
import com.agrilink.auth.domain.Sex;
import com.agrilink.auth.service.AuthService;
import com.agrilink.auth.service.UserService;
import jakarta.validation.Validator;
import com.agrilink.catalog.domain.Category;
import com.agrilink.catalog.domain.Unit;
import com.agrilink.catalog.repository.CategoryRepository;
import com.agrilink.catalog.repository.UnitRepository;
import com.agrilink.common.error.ApiException;
import com.agrilink.dashboard.service.DashboardService;
import com.agrilink.order.api.CreateOrderRequest;
import com.agrilink.order.api.DeliveryRequest;
import com.agrilink.order.service.OrderService;
import com.agrilink.payment.api.PaymentReportRequest;
import com.agrilink.payment.domain.PaymentStatus;
import com.agrilink.payment.service.PaymentService;
import com.agrilink.product.api.ProductRequest;
import com.agrilink.product.repository.ProductRepository;
import com.agrilink.product.service.ProductService;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

import java.math.BigDecimal;
import java.time.LocalDate;

@SpringBootTest
@ActiveProfiles("test")
class FarmBackendApplicationTests {
    @Autowired AuthService auth;
    @Autowired UserService accounts;
    @Autowired Validator validator;
    @Autowired ProductRepository products;
    @Autowired ProductService listings;
    @Autowired CategoryRepository categories;
    @Autowired UnitRepository units;
    @Autowired OrderService orders;
    @Autowired PaymentService payments;
    @Autowired DashboardService dashboards;

    @Test
    void applicationClassLoads() {}

    @Test
    void accountDetailsRequireNameAndCanClearOptionalValues() {
        String email = "personal-details@farmz.test";
        String password = "local-test-only";
        LocalDate birthDate = LocalDate.of(1990, 6, 12);
        assertThat(validator.validate(new RegisterRequest(email, password,
                Role.BUYER, " ", null, null))).isNotEmpty();
        assertThat(validator.validate(new PersonalDetailsRequest("Dara Sok",
                LocalDate.now().plusDays(1), null))).isNotEmpty();

        auth.register(new RegisterRequest(email, password, Role.BUYER,
                " Dara Sok ", birthDate, Sex.FEMALE));
        var stored = accounts.me(email);
        assertThat(stored.fullName()).isEqualTo("Dara Sok");
        assertThat(stored.dateOfBirth()).isEqualTo(birthDate);
        assertThat(stored.sex()).isEqualTo(Sex.FEMALE);

        accounts.updatePersonalDetails(email, new PersonalDetailsRequest("Dara S.", null, null));
        var updated = accounts.me(email);
        assertThat(updated.fullName()).isEqualTo("Dara S.");
        assertThat(updated.dateOfBirth()).isNull();
        assertThat(updated.sex()).isNull();
    }

    @Test
    void orderCompletionRequiresTrustedTestPaymentAndUpdatesSales() {
        String farmer = "farmer@farmz.test";
        String buyer = "buyer@farmz.test";
        String testPassword = "local-test-only";
        auth.register(new RegisterRequest(farmer, testPassword, Role.FARMER, "Farmer Test", null, null));
        auth.register(new RegisterRequest(buyer, testPassword, Role.BUYER, "Buyer Test", null, null));
        assertThat(auth.login(new LoginRequest(farmer, testPassword)).role())
                .isEqualTo(Role.FARMER);
        var buyerSession = auth.login(new LoginRequest(buyer, testPassword));
        assertThat(buyerSession.role()).isEqualTo(Role.BUYER);
        auth.logout(buyerSession.refreshToken());
        assertThatThrownBy(() -> auth.refresh(buyerSession.refreshToken()))
                .isInstanceOf(ApiException.class);

        categories.save(new Category("Rice", "Rice"));
        units.save(new Unit("KG", "kg"));
        var product =
                listings.create(
                        farmer,
                        new ProductRequest("Rice", new BigDecimal("2.50"), "USD", BigDecimal.TEN));
        listings.update(
                product.id(),
                farmer,
                new ProductRequest("Fresh rice", new BigDecimal("2.50"), "USD", BigDecimal.TEN));
        assertThat(listings.mine(farmer))
                .extracting(listing -> listing.title())
                .containsExactly("Fresh rice");
        assertThatThrownBy(() -> listings.mine(buyer)).isInstanceOf(ApiException.class);
        var cancelled =
                orders.create(buyer, new CreateOrderRequest(product.id(), BigDecimal.ONE)).id();
        orders.accept(cancelled, farmer);
        assertThat(orders.cancel(cancelled, buyer).status()).isEqualTo("CANCELLED");
        assertThat(products.findById(product.id()).orElseThrow().getAvailableQty())
                .isEqualByComparingTo("10");
        var declined =
                orders.create(buyer, new CreateOrderRequest(product.id(), BigDecimal.ONE)).id();
        assertThat(orders.decline(declined, farmer).status()).isEqualTo("DECLINED");

        var order =
                orders.create(buyer, new CreateOrderRequest(product.id(), new BigDecimal("4")))
                        .id();
        assertThat(orders.accept(order, farmer).status()).isEqualTo("ACCEPTED");
        assertThat(products.findById(product.id()).orElseThrow().getAvailableQty())
                .isEqualByComparingTo("6");
        assertThatThrownBy(() -> payments.instructions(order, buyer))
                .isInstanceOf(ApiException.class);

        var delivery = new DeliveryRequest(new BigDecimal("3"), true);
        assertThat(orders.confirm(order, farmer, delivery).status()).isEqualTo("ACCEPTED");
        var delivered = orders.confirm(order, buyer, delivery);
        assertThat(delivered.status()).isEqualTo("AWAITING_PAYMENT");
        assertThat(delivered.paymentStatus()).isEqualTo(PaymentStatus.PENDING);
        assertThat(products.findById(product.id()).orElseThrow().getAvailableQty())
                .isEqualByComparingTo("7");
        assertThat(delivered.finalTotal()).isEqualByComparingTo("7.50");
        assertThat(orders.history(order, buyer))
                .extracting(event -> event.status())
                .containsExactly("REQUESTED", "ACCEPTED", "AWAITING_PAYMENT");

        var instructions = payments.instructions(order, buyer);
        assertThat(instructions.testOnly()).isTrue();
        var report =
                new PaymentReportRequest(
                        instructions.reference(), instructions.amount(), instructions.currency());
        var reported = payments.report(order, buyer, report);
        assertThat(orders.list(buyer))
                .anyMatch(
                        row ->
                                row.id().equals(order)
                                        && row.paymentStatus() == PaymentStatus.REPORTED);
        assertThat(reported.status()).isEqualTo(PaymentStatus.REPORTED);
        assertThatThrownBy(() -> payments.report(order, buyer, report))
                .isInstanceOf(ApiException.class);
        assertThat(payments.verify(reported.id(), reported.reference()).status())
                .isNotEqualTo(PaymentStatus.VERIFIED);
        assertThat(dashboards.farmer(farmer).verifiedSales()).isEqualByComparingTo("0");

        payments.createTrustedTestTransaction(reported.id());
        assertThat(payments.verify(reported.id(), reported.reference()).status())
                .isEqualTo(PaymentStatus.VERIFIED);
        assertThat(orders.get(order, buyer).status()).isEqualTo("COMPLETED");
        assertThat(orders.get(order, buyer).paymentStatus()).isEqualTo(PaymentStatus.VERIFIED);
        assertThat(dashboards.farmer(farmer).verifiedSales()).isEqualByComparingTo("7.50");
    }
}
