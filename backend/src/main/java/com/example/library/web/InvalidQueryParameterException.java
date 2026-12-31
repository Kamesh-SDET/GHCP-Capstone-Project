package com.example.library.web;

public class InvalidQueryParameterException extends RuntimeException {

    public InvalidQueryParameterException(String name, String reason) {
        super("Query parameter '" + name + "' " + reason);
    }
}
