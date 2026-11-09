#include "./utils/ht.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main() {
    FILE *fptr;
    fptr = fopen("../../inputs/7.txt", "r");
    if (fptr == NULL) {
        printf("Cannot open file\n");
        return 1;
    }

    int sum = 0;
    ht *loads = ht_create();

    int x;
    char id[9];
    int in, out;
    while (fscanf(fptr, "%d|%s %d %d", &x, &id, &in, &out) == 4) {
        int efficiency = 100 * out / in;
        if (efficiency < 97) {
            sum += efficiency;
            for (int i = 0; i < 9; i += 3) {
                char load[4] = {id[i], id[i + 1], id[i + 2], '\0'};
                void *load_efficiency = ht_get(loads, load);
                if (load_efficiency == NULL) {
                    int *load_efficiency = malloc(sizeof(int));
                    *load_efficiency = efficiency;
                    ht_set(loads, load, load_efficiency);
                } else {
                    int *val = (int *)load_efficiency;
                    *val += efficiency;
                }
            }
        }
    }
    fclose(fptr);

    int max = 0;
    hti it = ht_iterator(loads);
    while (ht_next(&it)) {
        int val = *(int *)it.value;
        if (val > max) {
            max = val;
        }
    }

    printf("%d\n%d\n", sum, max);
}
