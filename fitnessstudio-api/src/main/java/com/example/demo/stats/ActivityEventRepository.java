package com.example.demo.stats;

import org.springframework.data.jpa.repository.JpaRepository;

import java.time.Instant;

public interface ActivityEventRepository extends JpaRepository<ActivityEvent, Long> {

    int countByUser_IdAndTypeAndCreatedAtAfter(
            Long userId,
            ActivityType type,
            Instant after
    );
}
