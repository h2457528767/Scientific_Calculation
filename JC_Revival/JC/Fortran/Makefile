FC      = gfortran
FFLAGS  = -O3 -march=native -Wall -Wextra -std=f2018 -fcheck=bounds
TARGET  := twolevel
OBJ     := mod_obe.o main.o

all: $(TARGET)

$(TARGET): $(OBJ)
	$(FC) $(FFLAGS) -o $@ $(OBJ)

mod_obe.o: mod_obe.f90
	$(FC) $(FFLAGS) -c $< -o $@

main.o: main.f90 mod_obe.o
	$(FC) $(FFLAGS) -c $< -o $@

run: $(TARGET)
	@./$(TARGET) 1
	@./$(TARGET) 2
	@./$(TARGET) 3

plot: run
	python3 scripts/plot.py

clean:
	rm -f *.o *.mod $(TARGET) *.dat population.png

.PHONY: all run plot clean
