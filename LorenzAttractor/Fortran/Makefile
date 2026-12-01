FC      = gfortran
FFLAGS  = -O3 -march=native -Wall -Wextra -std=f2018
FFLAGS += -ffree-line-length-none
DBGFLAGS = -O0 -g -Wall -Wextra -fcheck=all -ffpe-trap=invalid,zero,overflow -fbacktrace

TARGET  = lorenz
OBJ     = mod_lorenz.o main.o
DATA    = lorenz_a.dat lorenz_b.dat

all: $(TARGET)

$(TARGET): $(OBJ)
	$(FC) $(FFLAGS) -o $@ $(OBJ)

mod_lorenz.o: mod_lorenz.f90
	$(FC) $(FFLAGS) -c $< -o $@

main.o: main.f90 mod_lorenz.o
	$(FC) $(FFLAGS) -c $< -o $@

# 数据文件依赖可执行文件：源码改了会自动重算
$(DATA): $(TARGET)
	./$(TARGET)

# make run 强制重算
run: $(TARGET)
	./$(TARGET)

# make plot：数据不存在时先算，存在时直接画
plot: $(DATA)
	python3 scripts/plot.py

# 需要导出 PNG 时用这个
plot-save: $(DATA)
	python3 scripts/plot.py --save

debug:
	$(FC) $(DBGFLAGS) mod_lorenz.f90 main.f90 -o $(TARGET)_dbg
	@echo "debug build -> ./$(TARGET)_dbg"

clean:
	rm -f *.o *.mod $(TARGET) $(TARGET)_dbg $(DATA) lorenz.png

.PHONY: all run plot plot-save debug clean
