package com.example.library;

import com.example.library.model.CreateBookRequest;
import com.example.library.service.LibraryService;
import com.example.library.web.ApiExceptionHandler;
import com.example.library.web.BookController;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.containsInAnyOrder;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.empty;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/** Each test starts with an empty catalog, so exact list contents can be asserted. */
class BookAvailabilityFilterTest {

    private LibraryService libraryService;
    private MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        libraryService = new LibraryService();
        mockMvc = MockMvcBuilders.standaloneSetup(new BookController(libraryService))
                .setControllerAdvice(new ApiExceptionHandler())
                .build();
    }

    @Test
    void availableTrueReturnsOnlyAvailableBooks() throws Exception {
        int a = addAvailable("A");
        addCheckedOut("B");

        mockMvc.perform(get("/api/books?available=true"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].id").value(contains(a)))
                .andExpect(jsonPath("$[0].available").value(true));
    }

    @Test
    void availableFalseReturnsOnlyCheckedOutBooks() throws Exception {
        addAvailable("A");
        int b = addCheckedOut("B");

        mockMvc.perform(get("/api/books?available=false"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].id").value(contains(b)))
                .andExpect(jsonPath("$[0].available").value(false));
    }

    @Test
    void omittedFilterReturnsAllBooksInIdOrder() throws Exception {
        int a = addAvailable("A");
        int b = addCheckedOut("B");

        mockMvc.perform(get("/api/books"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].id").value(contains(a, b)));
    }

    @Test
    void availableFalseReturnsEmptyArrayWhenNothingIsCheckedOut() throws Exception {
        addAvailable("A");

        mockMvc.perform(get("/api/books?available=false"))
                .andExpect(status().isOk())
                .andExpect(content().string("[]"));
    }

    @Test
    void availableTrueReturnsEmptyArrayWhenNothingIsAvailable() throws Exception {
        addCheckedOut("B");

        mockMvc.perform(get("/api/books?available=true"))
                .andExpect(status().isOk())
                .andExpect(content().string("[]"));
    }

    @ParameterizedTest
    @ValueSource(strings = {"maybe", "1", "yes", "TRUE", ""})
    void invalidOrEmptyFilterReturnsBadRequest(String value) throws Exception {
        mockMvc.perform(get("/api/books?available=" + value))
                .andExpect(status().isBadRequest())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_JSON))
                .andExpect(jsonPath("$.message").value(containsString("available")));
    }

    @Test
    void checkoutAndReturnMoveBookBetweenFilters() throws Exception {
        int id = addAvailable("A");

        mockMvc.perform(post("/api/books/{id}/checkout", id)).andExpect(status().isOk());
        mockMvc.perform(get("/api/books?available=false"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].id").value(contains(id)));
        mockMvc.perform(get("/api/books?available=true"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].id").value(empty()));

        mockMvc.perform(post("/api/books/{id}/return", id)).andExpect(status().isOk());
        mockMvc.perform(get("/api/books?available=true"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].id").value(contains(id)));
        mockMvc.perform(get("/api/books?available=false"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].id").value(empty()));
    }

    @Test
    void filteredBooksKeepIdOrderAndFields() throws Exception {
        int a = addAvailable("A");
        addCheckedOut("B");
        int c = addAvailable("C");

        mockMvc.perform(get("/api/books?available=true"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].id").value(contains(a, c)))
                .andExpect(jsonPath("$[0].keys()")
                        .value(containsInAnyOrder("id", "title", "author", "available")))
                .andExpect(jsonPath("$[1].keys()")
                        .value(containsInAnyOrder("id", "title", "author", "available")));
    }

    private int addAvailable(String title) {
        return Math.toIntExact(libraryService.add(new CreateBookRequest(title, "Author " + title)).id());
    }

    private int addCheckedOut(String title) {
        int id = addAvailable(title);
        libraryService.checkout(id);
        return id;
    }
}
