# Carbon Emission Calculator

This is a small calculator that helps you estimate your daily carbon emissions from the modes of tranport you use and the distance you cover.

The program asks how many trips the user makes in a day. For each trip, the user selects a transport mode and enters the total distance travelled. The calculator estimates emissions for each trip, adds them together, and displays daily, weekly, monthly, and yearly totals.

You can find it here http://127.0.0.1:8000

## Transport modes and emission factors

The program currently uses these emission factors:

| Transport mode | Emission factor |
|---|---:|
| Car | 153.3 g CO2e/km |
| Train | 35 g CO2e/km |
| Bus | 90 g CO2e/km |
| Bicycle or walking | 0 g CO2e/km |
| Plane | 254.3 g CO2e/km |

These are the values currently defined in the source code. Emission factors can vary depending on vehicle type, occupancy, energy source, and methodology, so the results should be treated as estimates.

## Compile and run

Compile and run the calculator interactively:

```bash
gcc -std=c11 -Wall -Wextra -pedantic -O2 carbonemission.c -o carbon-calculator
./carbon-calculator
```

To provide trip details as command-line arguments, pass the trip count followed by
a transport option and distance for each trip. For example, one car trip of 10 km:

```bash
./carbon-calculator 1 1 10
```

Transport options are 1 for car, 2 for train, 3 for bus, 4 for bicycle or walking,
and 5 for plane.

## Run with Docker

Build the Docker image from the project directory:

```bash
docker build -t carbonemission:1.0 .
```

Run the program interactively:

```bash
docker run --rm -it carbonemission:1.0
```

The Dockerfile compiles `carbonemission.c` into the container executable.

## How the calculations work

For each trip:

```text
trip emissions = distance in km × emission factor
```

The program adds the emissions from all trips to calculate the daily total.

It then estimates longer periods using:

```text
weekly emissions = daily emissions × 7
monthly emissions = daily emissions × 30
yearly emissions = daily emissions × 365
```

The emission factors are expressed in grams of CO2e per kilometre. The program divides the totals by 1,000 to display the results in kilograms of CO2e.

The monthly result assumes a 30-day month.

## Validation of input 

The program checks that:
- The number of trips is a positive whole number.
- The transport selection is between 1 and 5.
- The distance is a non-negative number.
- Invalid entries do not count as completed trips.



## Limitations

- The calculator assumes the entered distance represents the total distance for that transport mode on that day.
- Weekly, monthly, and yearly results assume that the user has the same daily travel pattern throughout the whole time.
- The monthly estimate uses 30 days however there are months with 31 or 28 days
- The emission factors are just averages. eg: Different cars emit different amounts of Carbon. The emission factors per person per km in the shared modes of transport like the train, the bus and the plane also assume that they are fully packed and therefore divides the emission factor per km by the full capacity of the vessel.
-For the bicycle the emission factor is 0 since the program only considers the operational emissions and not the emissions during its assembly and manufacture.