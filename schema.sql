-- Event Ticket Booking System
-- MySQL database schema based on the corrected project report.
-- Import this file into MySQL Workbench or run it with the MySQL client.

CREATE DATABASE IF NOT EXISTS event_ticket_booking;
USE event_ticket_booking;

CREATE TABLE IF NOT EXISTS Customer (
    Customer_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(150) NOT NULL UNIQUE,
    Password VARCHAR(255) NOT NULL,
    Phone_Number VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS Event (
    Event_ID INT AUTO_INCREMENT PRIMARY KEY,
    Event_Name VARCHAR(150) NOT NULL,
    Event_Category VARCHAR(80),
    Event_Date DATE NOT NULL,
    Event_Time TIME,
    Venue VARCHAR(200) NOT NULL,
    Description TEXT
);

CREATE TABLE IF NOT EXISTS Ticket (
    Ticket_ID INT AUTO_INCREMENT PRIMARY KEY,
    Event_ID INT NOT NULL,
    Ticket_Category VARCHAR(80) NOT NULL,
    Ticket_Price DECIMAL(10,2) NOT NULL,
    Total_Seats INT NOT NULL,
    Available_Seats INT NOT NULL,
    CONSTRAINT fk_ticket_event FOREIGN KEY (Event_ID)
        REFERENCES Event(Event_ID) ON DELETE CASCADE,
    CONSTRAINT chk_ticket_price CHECK (Ticket_Price >= 0),
    CONSTRAINT chk_ticket_seats CHECK (
        Total_Seats >= 0 AND Available_Seats >= 0
        AND Available_Seats <= Total_Seats
    )
);

CREATE TABLE IF NOT EXISTS Booking (
    Booking_ID INT AUTO_INCREMENT PRIMARY KEY,
    Customer_ID INT NOT NULL,
    Event_ID INT NOT NULL,
    Ticket_ID INT NOT NULL,
    Quantity INT NOT NULL,
    Total_Amount DECIMAL(10,2) NOT NULL,
    Booking_Date DATETIME DEFAULT CURRENT_TIMESTAMP,
    Booking_Status VARCHAR(30) DEFAULT 'Pending',
    CONSTRAINT fk_booking_customer FOREIGN KEY (Customer_ID)
        REFERENCES Customer(Customer_ID),
    CONSTRAINT fk_booking_event FOREIGN KEY (Event_ID)
        REFERENCES Event(Event_ID),
    CONSTRAINT fk_booking_ticket FOREIGN KEY (Ticket_ID)
        REFERENCES Ticket(Ticket_ID),
    CONSTRAINT chk_booking_quantity CHECK (Quantity > 0),
    CONSTRAINT chk_booking_amount CHECK (Total_Amount >= 0)
);

CREATE TABLE IF NOT EXISTS Payment (
    Payment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Booking_ID INT NOT NULL,
    Payment_Method VARCHAR(50),
    Transaction_ID VARCHAR(120),
    Payment_Amount DECIMAL(10,2) NOT NULL,
    Payment_Status VARCHAR(30) DEFAULT 'Pending',
    CONSTRAINT fk_payment_booking FOREIGN KEY (Booking_ID)
        REFERENCES Booking(Booking_ID),
    CONSTRAINT chk_payment_amount CHECK (Payment_Amount >= 0)
);

-- Sample event and ticket data for initial testing
INSERT INTO Event
(Event_Name, Event_Category, Event_Date, Event_Time, Venue, Description)
VALUES
('Music Concert', 'Music', '2027-02-15', '18:00:00',
 'University Auditorium', 'Sample event for testing the booking system');

INSERT INTO Ticket
(Event_ID, Ticket_Category, Ticket_Price, Total_Seats, Available_Seats)
VALUES
(1, 'Regular', 500.00, 100, 100),
(1, 'VIP', 1000.00, 25, 25);
