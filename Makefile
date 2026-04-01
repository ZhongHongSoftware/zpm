# Zeta Package Manager Makefile
# 作者: Zeta <3380089537@qq.com>

PREFIX ?= /usr
BINDIR = $(PREFIX)/bin
LIBDIR = $(PREFIX)/lib/zpm
CONFDIR = /etc/zpm
DOCDIR = $(PREFIX)/share/doc/zpm
LICENSEDIR = $(PREFIX)/share/licenses/zpm

# 包信息
PKGNAME = zpm
PKGVER = 1.0.0
PKGREL = 1

# 源码目录
SRCDIR = $(PKGNAME)-$(PKGVER)
SRCARCHIVE = $(PKGNAME)-$(PKGVER).tar.gz

.PHONY: all install uninstall clean test dist package srcinfo

all:
	@echo "Zeta Package Manager (ZPM)"
	@echo ""
	@echo "使用方法:"
	@echo "  make install       安装 ZPM"
	@echo "  make uninstall     卸载 ZPM"
	@echo "  make dist          创建源码压缩包"
	@echo "  make package       构建 Arch 包"
	@echo "  make clean         清理构建文件"
	@echo "  make test          运行测试"

# 创建源码压缩包 (用于 AUR 构建)
dist:
	@echo "创建源码压缩包..."
	@rm -rf $(SRCDIR) $(SRCARCHIVE)
	@mkdir -p $(SRCDIR)
	@for item in bin lib config docs examples install.sh LICENSE Makefile PKGBUILD README.md .SRCINFO; do \
		if [ -e $$item ]; then cp -r $$item $(SRCDIR)/ 2>/dev/null || true; fi; \
	done
	@tar -czf $(SRCARCHIVE) $(SRCDIR)
	@rm -rf $(SRCDIR)
	@echo "源码压缩包已创建: $(SRCARCHIVE)"
	@ls -lh $(SRCARCHIVE)

# 构建 Arch 包
package: dist
	@echo "构建 ZPM Arch 包..."
	makepkg -sf

# 仅运行 makepkg (假设源码包已存在)
makepkg:
	@echo "运行 makepkg..."
	makepkg -sf

# 生成 .SRCINFO
gensrcinfo:
	@echo "生成 .SRCINFO..."
	makepkg --printsrcinfo > .SRCINFO

install:
	@echo "安装 ZPM..."
	install -dm755 $(DESTDIR)$(BINDIR)
	install -dm755 $(DESTDIR)$(LIBDIR)/sh
	install -dm755 $(DESTDIR)$(LIBDIR)/python
	install -dm755 $(DESTDIR)$(CONFDIR)
	install -dm755 $(DESTDIR)$(DOCDIR)
	install -dm755 $(DESTDIR)$(LICENSEDIR)
	install -Dm755 bin/zpm $(DESTDIR)$(BINDIR)/zpm
	install -Dm644 lib/sh/*.sh $(DESTDIR)$(LIBDIR)/sh/
	install -Dm755 lib/python/*.py $(DESTDIR)$(LIBDIR)/python/
	install -Dm644 config/zpm.conf $(DESTDIR)$(CONFDIR)/zpm.conf
	install -Dm644 docs/README.md $(DESTDIR)$(DOCDIR)/README.md
	install -Dm644 LICENSE $(DESTDIR)$(LICENSEDIR)/LICENSE 2>/dev/null || true
	@echo "安装完成!"

uninstall:
	@echo "卸载 ZPM..."
	rm -f $(DESTDIR)$(BINDIR)/zpm
	rm -rf $(DESTDIR)$(LIBDIR)
	rm -rf $(DESTDIR)$(CONFDIR)
	rm -rf $(DESTDIR)$(DOCDIR)
	rm -rf $(DESTDIR)$(LICENSEDIR)
	@echo "卸载完成!"

clean:
	@echo "清理..."
	rm -rf build/
	rm -rf pkg/
	rm -rf src/
	rm -f *.pkg.tar.zst
	rm -f $(SRCARCHIVE)
	rm -rf $(PKGNAME)-$(PKGVER)/
	@echo "清理完成!"

test:
	@echo "运行测试..."
	bash -n bin/zpm
	bash -n lib/sh/*.sh
	python3 -m py_compile lib/python/*.py
	@echo "测试完成!"

# 本地安装
local-install:
	$(MAKE) install PREFIX=$(HOME)/.local
