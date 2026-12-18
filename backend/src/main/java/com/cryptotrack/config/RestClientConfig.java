package com.cryptotrack.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.web.client.RestClient;

@Configuration
public class RestClientConfig {

    @Bean
    public RestClient coinGeckoRestClient(
        @Value("${app.coingecko.base-url}") String baseUrl,
        @Value("${app.coingecko.api-key:}") String apiKey
    ) {
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(6000);
        factory.setReadTimeout(8000);

        RestClient.Builder builder = RestClient.builder()
            .baseUrl(baseUrl)
            .requestFactory(factory)
            .defaultHeader("Accept", "application/json")
            .defaultHeader("User-Agent", "CryptoTrack-Backend/1.0");

        if (apiKey != null && !apiKey.isBlank()) {
            builder.defaultHeader("x-cg-demo-api-key", apiKey.trim());
        }
        return builder.build();
    }
}
