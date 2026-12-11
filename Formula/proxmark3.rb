class Proxmark3 < Formula
  desc "RRG/Iceman Proxmark3 client and firmware bundle"
  homepage "https://github.com/RfidResearchGroup/proxmark3"
  url "https://github.com/RfidResearchGroup/proxmark3/archive/refs/tags/v4.23346.tar.gz"
  sha256 "5d727313d912d8d758365d3528fbf8af7463e5deec23a9bef79f1fab4fd0c66d"
  license "GPL-3.0-or-later"
  revision 1
  head "https://github.com/RfidResearchGroup/proxmark3.git", branch: "master"

  disable! date:    "2026-12-11",
           because: "was split. Unlink it, then use proxmark-client or proxmark-client-gui with proxmark-firmware-*"
end
