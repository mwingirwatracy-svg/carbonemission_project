#include <stdio.h>
//the carbon emission factors of each mode of transport per km
#define CAR 153.3
#define TRAIN 35
#define BUS 90
#define BIKE_WALKING 0
#define PLANE 254.3

void clearInput(void);

int main() {
    int trips;          //number of journeys made in a day
    int choice;         //which mode of transport
    double distance;    //distance covered in day using that specific mode of transport
    float carbonFactor; //how much carbon is emitted per km by that mode of transport
    double emissions;   //how much carbon is emitted in total in a day by that mode of transport
    double emPerday = 0, emPerweek, emPermonth, emPeryear;  //the emissions multiplied to the amount per 
                                                            //day, week, month and year

    printf("=========== CARBON EMISSION CALCULATOR ===========\n\n\n");
    printf("Hi there, we are the carbon police!!\nNo need to worry though we're only here to help you measure your emission and understand your impact.\n");
    printf("Your journey may seem short, but what is its environmental impact?\n");
    printf("==================================================================================================\n\n");
    
    while (1) {
        int inputResult;

        printf("How many trips do you make in a day? ");
        inputResult = scanf("%d", &trips);

        if (inputResult == EOF) {
            printf("\nUnable to read the number of trips.\n");
            return 1;
        }

        clearInput();

        if (inputResult == 1 && trips > 0) {
            break;
        }

        printf("Invalid response! Please enter a positive whole number of trips.\n");
    }

    printf("\n");

    for (int i = 0; i < trips; i++){
        printf("Which mode of transport do you use?\n");
        printf("\n1. Car\n2. Train\n3. Bus\n4. Bicycle or walking\n5. Plane\n");
        printf("\nEnter option 1, 2, 3, 4 or 5: ");
        printf("\n");

        int inputResult = scanf("%d", &choice);
        if (inputResult == EOF) {
            printf("\nUnable to read the transport choice.\n");
            return 1;
        }
        clearInput();

        if (inputResult != 1 || choice < 1 || choice > 5) {
            printf("Invalid choice! Please enter a number corresponding to the mode of transport.\n\n");
            i--;
            continue;
        }

        printf("Enter the total distance you cover daily with this mode (in km): ");
        printf("\n");

        if (scanf("%lf", &distance) != 1 || distance < 0){
            printf("Invalid distance! Please try again.\n\n");
            clearInput();
            i--;
            continue;
        }
        clearInput();

        switch (choice) {
            case 1:
                carbonFactor = CAR;
                break;
            
            case 2:
                carbonFactor = TRAIN;
                break;
            
            case 3:
                carbonFactor = BUS;
                break;

            case 4:
                carbonFactor = BIKE_WALKING;
                break;

            case 5:
                carbonFactor = PLANE;
                break;

            default:
                printf("Invalid choice! Please try again.\n\n");
                i--;
                continue;
        }

        printf("Calculating your carbon emission results...\n");

        //calculating the emissions per km
        emissions = carbonFactor * distance;

        //calculating the daily emissions
        emPerday += emissions;
    }

    emPerweek = emPerday * 7;
    emPermonth = emPerday * 30;
    emPeryear = emPerday * 365;


    printf("\n\n=========== THIS IS YOUR CARBON FOOTPRINT ===========\n\n");
    printf("Your transport emits:\n\n");
    printf("%.3lf  kg CO2e per day\n", emPerday / 1000);
    printf("%.3lf  kg CO2e per week\n", emPerweek / 1000);
    printf("%.3lf  kg CO2e per month\n", emPermonth / 1000);
    printf("%.3lf  kg CO2e per year\n", emPeryear / 1000);

    return 0;
}

/*
clearInput discards any invalid input entered allowing the user to re-enter 
valid input when prompted again
*/

void clearInput(void) {
    int c;
    while ((c = getchar()) != '\n' && c != EOF) {
    }
}





