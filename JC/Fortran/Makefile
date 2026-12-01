FC      = gfortran
FFLAGS  = -O3 -march=native -Wall -Wextra -std=f2018 -fcheck=bounds

TARGET  = twolevel
OBJ     = mod_obe.o main.o
STAMP   = .data.stamp

# 默认目标：编译 + 生成全部数据
all: $(TARGET) $(STAMP)

$(TARGET): $(OBJ)
	$(FC) $(FFLAGS) -o $@ $(OBJ)

mod_obe.o: mod_obe.f90
	$(FC) $(FFLAGS) -c $< -o $@

main.o: main.f90 mod_obe.o
	$(FC) $(FFLAGS) -c $< -o $@

# 数据只算一次；源码更新导致 twolevel 变新时才会重算
$(STAMP): $(TARGET)
	./$(TARGET)
	@touch $(STAMP)

# 只画图，不重算
plot:
	python3 scripts/plot.py

# 需要导出 PNG
plot-save:
	python3 scripts/plot.py --save

clean:
	rm -f *.o *.mod $(TARGET) $(STAMP) \
	      pop_mode1.dat pop_mode2.dat pop_mode3.dat final_cw.dat *.png

.PHONY: all plot plot-save clean
