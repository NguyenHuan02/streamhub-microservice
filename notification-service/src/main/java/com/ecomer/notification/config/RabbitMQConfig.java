package com.ecomer.notification.config;

import org.springframework.amqp.core.*;
import org.springframework.amqp.rabbit.config.SimpleRabbitListenerContainerFactory;
import org.springframework.amqp.rabbit.connection.ConnectionFactory;
import org.springframework.amqp.support.converter.Jackson2JsonMessageConverter;
import org.springframework.amqp.support.converter.MessageConverter;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class RabbitMQConfig {

    public static final String NOTIFICATION_QUEUE = "notification-queue";
    public static final String USER_EXCHANGE = "user-exchange";
    public static final String PRODUCT_EXCHANGE = "product-exchange";

    @Bean
    public MessageConverter jsonMessageConverter() {
        return new Jackson2JsonMessageConverter();
    }

    @Bean
    public SimpleRabbitListenerContainerFactory rabbitListenerContainerFactory(ConnectionFactory connectionFactory) {
        SimpleRabbitListenerContainerFactory factory = new SimpleRabbitListenerContainerFactory();
        factory.setConnectionFactory(connectionFactory);
        factory.setMessageConverter(jsonMessageConverter());
        return factory;
    }

    @Bean
    public Queue notificationQueue() {
        return new Queue(NOTIFICATION_QUEUE, true);
    }

    @Bean
    public TopicExchange userExchange() {
        return new TopicExchange(USER_EXCHANGE, true, false);
    }

    @Bean
    public TopicExchange productExchange() {
        return new TopicExchange(PRODUCT_EXCHANGE, true, false);
    }

    @Bean
    public Binding userFollowedBinding(Queue notificationQueue, TopicExchange userExchange) {
        return BindingBuilder.bind(notificationQueue).to(userExchange).with("user.followed");
    }

    @Bean
    public Binding userUpgradeApprovedBinding(Queue notificationQueue, TopicExchange userExchange) {
        return BindingBuilder.bind(notificationQueue).to(userExchange).with("user.upgrade.approved");
    }

    @Bean
    public Binding userUpgradeRejectedBinding(Queue notificationQueue, TopicExchange userExchange) {
        return BindingBuilder.bind(notificationQueue).to(userExchange).with("user.upgrade.rejected");
    }

    @Bean
    public Binding userUpdatedBinding(Queue notificationQueue, TopicExchange userExchange) {
        return BindingBuilder.bind(notificationQueue).to(userExchange).with("user.updated");
    }

    @Bean
    public Binding videoUploadedBinding(Queue notificationQueue, TopicExchange productExchange) {
        return BindingBuilder.bind(notificationQueue).to(productExchange).with("video.uploaded");
    }

    @Bean
    public Binding videoCommentedBinding(Queue notificationQueue, TopicExchange productExchange) {
        return BindingBuilder.bind(notificationQueue).to(productExchange).with("video.commented");
    }

    @Bean
    public Binding commentRepliedBinding(Queue notificationQueue, TopicExchange productExchange) {
        return BindingBuilder.bind(notificationQueue).to(productExchange).with("comment.replied");
    }

    @Bean
    public Binding videoLikedBinding(Queue notificationQueue, TopicExchange productExchange) {
        return BindingBuilder.bind(notificationQueue).to(productExchange).with("video.liked");
    }
}
