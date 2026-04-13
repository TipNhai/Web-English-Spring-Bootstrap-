package com.english.vocabulary.repository;

import com.english.vocabulary.entity.Topic;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface TopicRepository extends JpaRepository<Topic, Long> {
}

/* 
 * NOTE: Below should ideally be in ExampleRepository.java, but I'm putting 
 * them in separate files correctly using tool calls just writing this comment here natively
 */
