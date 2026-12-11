from gpiozero import DigitalInputDevice
from time import sleep
import requests

sensor = DigitalInputDevice(17)

SERVER_URL = "http://192.168.0.58:5001/api/water"

refill_count = 0
previous_state = sensor.value

print("Dog bowl monitoring started.")

def send_data(water_present, count):
    data = {
        "water_present": bool(water_present),
        "refill_count": count
    }

    try:
        response = requests.post(SERVER_URL, json=data, timeout=3)
        response.raise_for_status()
        print("Data sent to server successfully.")
    except requests.RequestException as error:
        print("Could not send data:", error)

try:
    #send intial state to  server
    send_data(previous_state, refill_count)

    while True:
        current_state = sensor.value
        
        # count refill when water changes to present
        if current_state and not previous_state:
            refill_count += 1
            print("Refill detected! Total refills:", refill_count)

        if current_state:
            print("Water present")
        else:
            print("No water")

        #send updates when state changes
        if current_state != previous_state:
            send_data(current_state, refill_count)

        previous_state = current_state
        sleep(1)

except KeyboardInterrupt:
    print("\nMonitoring stopped.")
finally:
    sensor.close()
