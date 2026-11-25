#include "./utils/ht.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    int distance;
    char to[4];
    int rubbish;
} Node;

int main() {
    FILE *fptr;
    fptr = fopen("../../inputs/8.txt", "r");
    if (fptr == NULL) {
        printf("Cannot open file\n");
        return 1;
    }

    ht *nodes = ht_create();
    ht *chutes = ht_create();

    char from[4];
    int distance;
    char to[4];
    from[3] = '\0';
    to[3] = '\0';
    while (fscanf(fptr, "%3c-[%d]>%3c\n", from, &distance, to) == 3) {
        printf("%s %d %s\n", from, distance, to);

        Node *node = (Node *)malloc(sizeof(Node *));
        node->distance = distance;
        node->rubbish = 0;
        strcpy(node->to, to);

        ht_set(nodes, from, node);
        int dummy = 0;
        ht_set(chutes, from, &dummy);
    }

    char name[4];
    name[3] = '\0';
    int rubbish;
    while (fscanf(fptr, "%3c %d\n", name, &rubbish) == 2) {
        if (name == "inc") {
            continue;
        }
        Node *node = ht_get(nodes, name);
        node->rubbish = rubbish;
    }

    fclose(fptr);

    hti it = ht_iterator(nodes);
    while (ht_next(&it)) {
        Node *node = (Node *)it.value;
        ht_delete(chutes, node->to);
    }

    int best_time = 999999;
    it = ht_iterator(chutes);
    while (ht_next(&it)) {
        int time = 0;
        char *name = (char *)it.key;
        printf("name: %s\n", name);
        while (strcmp(name, "inc") != 0) {
            Node *node = ht_get(nodes, name);
            printf("to: %s\n", node->to);
            time += node->distance;
            name = node->to;
        }
        if (time < best_time) {
            best_time = time;
        }
    }

    printf("%d\n", best_time);
}
