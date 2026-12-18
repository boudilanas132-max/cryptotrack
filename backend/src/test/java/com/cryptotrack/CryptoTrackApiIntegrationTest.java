package com.cryptotrack;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import static org.hamcrest.Matchers.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class CryptoTrackApiIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    private String loginAndGetToken(String email, String password) throws Exception {
        String body = objectMapper.writeValueAsString(java.util.Map.of("email", email, "password", password));
        MvcResult result = mockMvc.perform(post("/api/auth/login")
                .contentType(MediaType.APPLICATION_JSON)
                .content(body))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.token").isNotEmpty())
            .andReturn();
        JsonNode json = objectMapper.readTree(result.getResponse().getContentAsString());
        return json.get("token").asText();
    }

    @Test
    void healthAndSwaggerShouldBeAccessible() throws Exception {
        mockMvc.perform(get("/api/health"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("UP"));

        mockMvc.perform(get("/v3/api-docs"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.info.title").value("CryptoTrack REST API"));
    }

    @Test
    void registerLoginProfileFavoritesAndTradingFlow() throws Exception {
        // BF01 Register
        String registerBody = """
            {
              "fullName": "Et-thami Rania",
              "email": "rania@cryptotrack.com",
              "password": "Password123!",
              "preferredCurrency": "USD"
            }
            """;

        MvcResult regResult = mockMvc.perform(post("/api/auth/register")
                .contentType(MediaType.APPLICATION_JSON)
                .content(registerBody))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.token").isNotEmpty())
            .andExpect(jsonPath("$.user.email").value("rania@cryptotrack.com"))
            .andExpect(jsonPath("$.user.role").value("USER"))
            .andReturn();

        String token = objectMapper.readTree(regResult.getResponse().getContentAsString()).get("token").asText();

        // Duplicate registration returns 409
        mockMvc.perform(post("/api/auth/register")
                .contentType(MediaType.APPLICATION_JSON)
                .content(registerBody))
            .andExpect(status().isConflict());

        // BF03 Profile get & update
        mockMvc.perform(get("/api/users/me")
                .header("Authorization", "Bearer " + token))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.fullName").value("Et-thami Rania"));

        mockMvc.perform(put("/api/users/me")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {"fullName":"Et-thami Rania Updated","preferredCurrency":"EUR"}
                    """))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.fullName").value("Et-thami Rania Updated"))
            .andExpect(jsonPath("$.preferredCurrency").value("EUR"));

        // BF04 & BF06 List cryptos & get chart fallback
        MvcResult cryptoRes = mockMvc.perform(get("/api/cryptos")
                .header("Authorization", "Bearer " + token))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$", hasSize(greaterThanOrEqualTo(10))))
            .andReturn();

        Long btcId = objectMapper.readTree(cryptoRes.getResponse().getContentAsString()).get(0).get("id").asLong();

        mockMvc.perform(get("/api/cryptos/" + btcId + "/chart?days=7"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.prices", hasSize(greaterThan(5))));

        // BF07 Favorites
        mockMvc.perform(post("/api/favorites/" + btcId)
                .header("Authorization", "Bearer " + token))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.isFavorite").value(true));

        mockMvc.perform(get("/api/favorites")
                .header("Authorization", "Bearer " + token))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$", hasSize(1)));

        mockMvc.perform(delete("/api/favorites/" + btcId)
                .header("Authorization", "Bearer " + token))
            .andExpect(status().isNoContent());

        // BF08 Portfolio default created on registration
        MvcResult portfoliosRes = mockMvc.perform(get("/api/portfolios")
                .header("Authorization", "Bearer " + token))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$", hasSize(1)))
            .andExpect(jsonPath("$[0].cashBalance").value(10000.0))
            .andReturn();

        Long portfolioId = objectMapper.readTree(portfoliosRes.getResponse().getContentAsString()).get(0).get("id").asLong();

        // BF09 Simulated BUY
        mockMvc.perform(post("/api/portfolios/" + portfolioId + "/transactions")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {"cryptoId": %d, "type": "BUY", "quantity": 0.05, "note": "Premier achat BTC"}
                    """.formatted(btcId)))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.type").value("BUY"));

        // Insufficient funds BUY should return 400
        mockMvc.perform(post("/api/portfolios/" + portfolioId + "/transactions")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {"cryptoId": %d, "type": "BUY", "quantity": 5.0}
                    """.formatted(btcId)))
            .andExpect(status().isBadRequest());

        // BF10 Simulated SELL
        mockMvc.perform(post("/api/portfolios/" + portfolioId + "/transactions")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {"cryptoId": %d, "type": "SELL", "quantity": 0.02, "note": "Prise de profit"}
                    """.formatted(btcId)))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.type").value("SELL"));

        // BF11 History & BF12 Stats
        mockMvc.perform(get("/api/portfolios/" + portfolioId + "/transactions")
                .header("Authorization", "Bearer " + token))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$", hasSize(2)));

        mockMvc.perform(get("/api/portfolios/" + portfolioId + "/stats")
                .header("Authorization", "Bearer " + token))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.distinctAssetsCount").value(1))
            .andExpect(jsonPath("$.totalTransactions").value(2));
    }

    @Test
    void adminEndpointsEnforceRoleAndWorkForAdmin() throws Exception {
        String userToken = loginAndGetToken("user@cryptotrack.com", "User123!");
        mockMvc.perform(get("/api/admin/stats")
                .header("Authorization", "Bearer " + userToken))
            .andExpect(status().isForbidden());

        String adminToken = loginAndGetToken("admin@cryptotrack.com", "Admin123!");
        mockMvc.perform(get("/api/admin/stats")
                .header("Authorization", "Bearer " + adminToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.totalUsers", greaterThanOrEqualTo(2)))
            .andExpect(jsonPath("$.activeCryptos", greaterThanOrEqualTo(10)));

        mockMvc.perform(get("/api/admin/users")
                .header("Authorization", "Bearer " + adminToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$", hasSize(greaterThanOrEqualTo(2))));

        // BF13 Admin adds a crypto
        mockMvc.perform(post("/api/admin/cryptos")
                .header("Authorization", "Bearer " + adminToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {
                      "coingeckoId": "uniswap",
                      "symbol": "UNI",
                      "name": "Uniswap",
                      "currentPrice": 12.50,
                      "marketCapRank": 20,
                      "active": true
                    }
                    """))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.symbol").value("UNI"));
    }
}
