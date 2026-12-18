package com.cryptotrack;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class CryptoTrackApplication {

    public static void main(String[] args) {
        SpringApplication.run(CryptoTrackApplication.class, args);
    }
}
