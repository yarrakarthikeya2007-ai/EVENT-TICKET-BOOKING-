# Event Ticket Booking System — API Notes

Base URL (local): `http://127.0.0.1:5000`

## GET /api/events
Returns the event list as JSON.
Example response:
```json
[{"id":1,"name":"College Cultural Fest","date":"2026-12-20","venue":"College Auditorium","price":150.0,"available":100}]
```

## GET /api/events/{event_id}
Returns one event. `404` if the event does not exist.

## POST /api/bookings
Content-Type: `application/json`
Request:
```json
{"event_id":1,"customer_name":"Demo User","quantity":2}
```
Success (`201`):
```json
{"booking_id":1,"event_id":1,"quantity":2,"total_amount":300.0,"status":"PENDING_PAYMENT","note":"Demo only: no live payment gateway is connected."}
```
Errors: `400` invalid input; `404` event missing; `409` insufficient ticket inventory.

## GET /api/bookings/{booking_id}
Returns booking details or `404`.

## API / payment status
These endpoints are locally implemented in the included Flask source. No external or live payment API is integrated. Payment gateway credentials must never be committed to a public repository. For production, add authentication, authorization, validation, secure payment-provider verification, HTTPS, and automated tests.
