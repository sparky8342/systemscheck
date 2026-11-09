#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define COLLISIONS_LEN 21

typedef struct {
    int x;
    int y;
    int vx;
    int vy;
} Asteroid;

int main() {
    FILE *fptr;
    fptr = fopen("../../inputs/6.txt", "r");
    if (fptr == NULL) {
        printf("Cannot open file\n");
        return 1;
    }

    char buffer[100];
    int no_lines = 0;
    while (fgets(buffer, sizeof(buffer), fptr) != NULL) {
        no_lines++;
    }
    rewind(fptr);

    Asteroid *asteroids[no_lines];

    int line = 0;
    int x, y, vx, vy;
    while (fscanf(fptr, "%d,%d %d,%d", &x, &y, &vx, &vy) == 4) {
        Asteroid *asteroid = (Asteroid *)malloc(sizeof(Asteroid));
        asteroid->x = x;
        asteroid->y = y;
        asteroid->vx = vx;
        asteroid->vy = vy;
        asteroids[line] = asteroid;
        line++;
    }
    fclose(fptr);

    int collisions[COLLISIONS_LEN];
    for (int i = 0; i < COLLISIONS_LEN; i++) {
        collisions[i] = 0;
    }

    for (int y = 1; y <= 10000; y++) {
        for (int i = 0; i < no_lines; i++) {
            asteroids[i]->x += asteroids[i]->vx;
            asteroids[i]->y += asteroids[i]->vy;
            for (int x = -10; x <= 10; x++) {
                if (asteroids[i]->x == x && asteroids[i]->y == y) {
                    collisions[x + 10]++;
                }
            }
        }
    }

    int min = collisions[0];
    for (int i = 1; i < COLLISIONS_LEN; i++) {
        if (collisions[i] < min) {
            min = collisions[i];
        }
    }

    printf("%d\n%d\n", collisions[10], min);
}
