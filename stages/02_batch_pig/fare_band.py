from pig_util import outputSchema

@outputSchema("fare_band:chararray")
def fare_band(fare):
    if fare is None:
        return 'Unknown'
    try:
        fare = float(fare)
    except (ValueError, TypeError):
        return 'Unknown'
    
    if fare < 15:
        return 'Low'
    elif 15 <= fare < 30:
        return 'Medium'
    else:
	    return 'High'