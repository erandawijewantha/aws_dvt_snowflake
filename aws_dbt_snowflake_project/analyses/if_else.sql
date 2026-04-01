{% set nights_booked = 1 %}


SELECT * {{ ref('bronze_bookings') }} 
{% if flag == 1 %}
    WHERE nights_booked > 1
{% else %}
    WHERE nights_booked = 1 
{% endif %}