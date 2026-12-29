package com.example.library.service;

public class BookConflictException extends RuntimeException {

    public BookConflictException(long id, String reason) {
        super("Book with id " + id + " " + reason);
    }
}
