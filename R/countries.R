# Country codes. The dated releases up to 2026-03-24 use two-letter codes
# in their raw files ("GB"), and the September 2025 enriched file and
# everything since 2026-06-26 use three-letter codes ("GBR"), so a country
# has to be looked up under both.
#
# ISO 3166-1 alpha-3 followed by alpha-2, for every country in Anthropic's
# own list, data/intermediate/iso_country_codes.csv in release_2025_09_15
# (which Anthropic built from the country list of GeoNames,
# https://www.geonames.org, CC BY 4.0). Kosovo carries GeoNames' XKX/XK.
# Kept as text: Namibia's two-letter code is "NA".
.aei_iso_pairs <- strsplit(trimws(paste0(
  "ABWAW AFGAF AGOAO AIAAI ALAAX ALBAL ANDAD ANTAN AREAE ARGAR ARMAM ",
  "ASMAS ATAAQ ATFTF ATGAG AUSAU AUTAT AZEAZ BDIBI BELBE BENBJ BESBQ ",
  "BFABF BGDBD BGRBG BHRBH BHSBS BIHBA BLMBL BLRBY BLZBZ BMUBM BOLBO ",
  "BRABR BRBBB BRNBN BTNBT BVTBV BWABW CAFCF CANCA CCKCC CHECH CHLCL ",
  "CHNCN CIVCI CMRCM CODCD COGCG COKCK COLCO COMKM CPVCV CRICR CUBCU ",
  "CUWCW CXRCX CYMKY CYPCY CZECZ DEUDE DJIDJ DMADM DNKDK DOMDO DZADZ ",
  "ECUEC EGYEG ERIER ESHEH ESPES ESTEE ETHET FINFI FJIFJ FLKFK FRAFR ",
  "FROFO FSMFM GABGA GBRGB GEOGE GGYGG GHAGH GIBGI GINGN GLPGP GMBGM ",
  "GNBGW GNQGQ GRCGR GRDGD GRLGL GTMGT GUFGF GUMGU GUYGY HKGHK HMDHM ",
  "HNDHN HRVHR HTIHT HUNHU IDNID IMNIM INDIN IOTIO IRLIE IRNIR IRQIQ ",
  "ISLIS ISRIL ITAIT JAMJM JEYJE JORJO JPNJP KAZKZ KENKE KGZKG KHMKH ",
  "KIRKI KNAKN KORKR KWTKW LAOLA LBNLB LBRLR LBYLY LCALC LIELI LKALK ",
  "LSOLS LTULT LUXLU LVALV MACMO MAFMF MARMA MCOMC MDAMD MDGMG MDVMV ",
  "MEXMX MHLMH MKDMK MLIML MLTMT MMRMM MNEME MNGMN MNPMP MOZMZ MRTMR ",
  "MSRMS MTQMQ MUSMU MWIMW MYSMY MYTYT NAMNA NCLNC NERNE NFKNF NGANG ",
  "NICNI NIUNU NLDNL NORNO NPLNP NRUNR NZLNZ OMNOM PAKPK PANPA PCNPN ",
  "PERPE PHLPH PLWPW PNGPG POLPL PRIPR PRKKP PRTPT PRYPY PSEPS PYFPF ",
  "QATQA REURE ROURO RUSRU RWARW SAUSA SCGCS SDNSD SENSN SGPSG SGSGS ",
  "SHNSH SJMSJ SLBSB SLESL SLVSV SMRSM SOMSO SPMPM SRBRS SSDSS STPST ",
  "SURSR SVKSK SVNSI SWESE SWZSZ SXMSX SYCSC SYRSY TCATC TCDTD TGOTG ",
  "THATH TJKTJ TKLTK TKMTM TLSTL TONTO TTOTT TUNTN TURTR TUVTV TWNTW ",
  "TZATZ UGAUG UKRUA UMIUM URYUY USAUS UZBUZ VATVA VCTVC VENVE VGBVG ",
  "VIRVI VNMVN VUTVU WLFWF WSMWS XKXXK YEMYE ZAFZA ZMBZM ZWEZW "
)), " +")[[1L]]

.aei_iso3 <- substr(.aei_iso_pairs, 1L, 3L)
.aei_iso2 <- substr(.aei_iso_pairs, 4L, 5L)

# Both codes of each country asked for, as a data frame with columns
# `asked`, `iso3` and `iso2`. Unknown codes are an error, so a typing slip
# never returns an empty table.
.aei_country_codes <- function(country) {
  if (!is.character(country) || length(country) == 0L || anyNA(country)) {
    cli::cli_abort(c(
      "{.arg country} must be one or more country codes, such as {.val GBR}.",
      "i" = "Namibia is {.code \"NAM\"} or {.code \"NA\"} in quotes."
    ), call = NULL)
  }
  code <- toupper(trimws(country))
  i <- match(code, .aei_iso3)
  j <- match(code, .aei_iso2)
  i[is.na(i)] <- j[is.na(i)]
  if (anyNA(i)) {
    bad <- country[is.na(i)]
    uk <- if ("UK" %in% toupper(bad)) c("i" = "The United Kingdom is {.val GBR}.")
    cli::cli_abort(c(
      "Unknown country code{?s}: {.val {bad}}.",
      "i" = "Use ISO 3166-1 codes, such as {.val GBR} or {.val GB}.", uk
    ), call = NULL)
  }
  data.frame(asked = country, iso3 = .aei_iso3[i], iso2 = .aei_iso2[i],
             stringsAsFactors = FALSE)
}
