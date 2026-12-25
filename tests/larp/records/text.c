/* A file for the recordings. */
#include <stdio.h>

static const char *names[] = { "one", "two", "three" };

int main(void)
{
	int i;

	for (i = 0; i < 3; i++) {
		if (i == 2)
			printf("the last: %s\n", names[i]); // two and one
		else
			printf("%d %s\n", i, names[i]);
	}
	return 0;
}
