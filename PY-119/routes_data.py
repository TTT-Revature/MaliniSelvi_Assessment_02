routes = { 

    "21G": ["Broadway", "Central", "Egmore", "Kilpauk", "Anna Nagar"], 

    "27C": ["Central", "Chetpet", "Nungambakkam", "T Nagar"], 

    "47A": ["Broadway", "Mylapore", "Adyar", "Thiruvanmiyur"], 

    "5C":  ["Anna Nagar", "Koyambedu", "Vadapalani", "T Nagar", "Saidapet", "Adyar"], 

    "12B": ["Egmore ", "Nungambakkam", "Vadapalani", "Nungambakkam"],   # trailing space, repeated stop 

    "19X": ["Koyambedu", "", "Porur"],                                 # blank stop 

} 

FARE_PER_STOP = 2 

MIN_FARE = 5          # minimum fare for each bus leg 

queries = [("Broadway", "T Nagar"), ("Kilpauk", "Adyar"), ("Mylapore", "Porur"), 

           ("Egmore", "Egmore"), ("Tambaram", "Adyar")] 