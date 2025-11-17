<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"    
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform" >

<xsl:output method="text" omit-xml-declaration="yes" encoding="ISO-8859-1"/>

<!-- Decimal / formatting variables -->
<xsl:decimal-format name="Standard" 
                    decimal-separator="."
                    grouping-separator=","
                    infinity="Infinity"
                    minus-sign="-"
                    NaN="?"
                    percent="%"
                    per-mille="&#2030;"
                    zero-digit="0" 
                    digit="#" 
                    pattern-separator=";" />
<xsl:variable name="DecPl3" select="'#0.000'"/>
<xsl:variable name="DecPl8" select="'#0.00000000'"/>

<!-- Job environment conversion (distance) -->
<xsl:variable name="DistUnit"   select="/JOBFile/Environment/DisplaySettings/DistanceUnits" />
<xsl:variable name="DistConvFactor">
  <xsl:choose>
    <xsl:when test="$DistUnit='Metres'">1.0</xsl:when>
    <xsl:when test="$DistUnit='InternationalFeet'">3.280839895</xsl:when>
    <xsl:when test="$DistUnit='USSurveyFeet'">3.2808333333357</xsl:when>
    <xsl:otherwise>1.0</xsl:otherwise>
  </xsl:choose>
</xsl:variable>

<!-- Main: output header then each WGS84 point -->
<xsl:template match="/">
  <!-- Emlid Project CSV header (exact order requested) -->
  <xsl:text>Name,Code,Description,Longitude,Latitude,Ellipsoidal height,Easting RMS,Northing RMS,Elevation RMS,Lateral RMS,Antenna height,Antenna height units,Solution status,Averaging start,Averaging end&#10;</xsl:text>

  <!-- Process Points that have WGS84 (as in your original stylesheet) -->
  <xsl:apply-templates select="JOBFile/Reductions/Point[WGS84]"/>
</xsl:template>

<!-- Per-point output in exact header order -->
<xsl:template match="Point">
  <!-- 1) Name -->
  <xsl:value-of select="Name"/><xsl:text>,</xsl:text>

  <!-- 2) Code -->
  <xsl:value-of select="Code"/><xsl:text>,</xsl:text>

  <!-- 3) Description (concat Description1 and Description2 if present) -->
  <xsl:variable name="desc">
    <xsl:choose>
      <xsl:when test="string-length(normalize-space(Description1)) &gt; 0 and string-length(normalize-space(Description2)) &gt; 0">
        <xsl:value-of select="concat(normalize-space(Description1),' ', normalize-space(Description2))"/>
      </xsl:when>
      <xsl:when test="string-length(normalize-space(Description1)) &gt; 0">
        <xsl:value-of select="normalize-space(Description1)"/>
      </xsl:when>
      <xsl:when test="string-length(normalize-space(Description2)) &gt; 0">
        <xsl:value-of select="normalize-space(Description2)"/>
      </xsl:when>
      <xsl:otherwise></xsl:otherwise>
    </xsl:choose>
  </xsl:variable>
  <xsl:value-of select="$desc"/><xsl:text>,</xsl:text>

  <!-- 4) Longitude (signed decimal degrees to 8 dp) -->
  <xsl:choose>
    <xsl:when test="number(WGS84/Longitude) = number(WGS84/Longitude)">
      <xsl:value-of select="format-number(number(WGS84/Longitude), $DecPl8, 'Standard')"/>
    </xsl:when>
    <xsl:otherwise></xsl:otherwise>
  </xsl:choose>
  <xsl:text>,</xsl:text>

  <!-- 5) Latitude (signed decimal degrees to 8 dp) -->
  <xsl:choose>
    <xsl:when test="number(WGS84/Latitude) = number(WGS84/Latitude)">
      <xsl:value-of select="format-number(number(WGS84/Latitude), $DecPl8, 'Standard')"/>
    </xsl:when>
    <xsl:otherwise></xsl:otherwise>
  </xsl:choose>
  <xsl:text>,</xsl:text>

  <!-- 6) Ellipsoidal height (WGS84/Height converted to job units) -->
  <xsl:choose>
    <xsl:when test="string(number(WGS84/Height)) != 'NaN'">
      <xsl:value-of select="format-number(number(WGS84/Height) * $DistConvFactor, $DecPl3, 'Standard')"/>
    </xsl:when>
    <xsl:otherwise></xsl:otherwise>
  </xsl:choose>
  <xsl:text>,</xsl:text>

  <!-- 7) Easting RMS
       NOTE: Trimble JobXML may not include these exact elements. If your XML contains
       an element such as WGS84/EastingRMS or StdDev/Easting use that XPath here.
       Otherwise leave blank or change to a default (e.g. 0).
  -->
  <xsl:choose>
    <xsl:when test="WGS84/EastingRMS and string(number(WGS84/EastingRMS)) = string(number(WGS84/EastingRMS))">
      <xsl:value-of select="format-number(number(WGS84/EastingRMS), $DecPl3, 'Standard')"/>
    </xsl:when>
    <xsl:otherwise></xsl:otherwise>
  </xsl:choose>
  <xsl:text>,</xsl:text>

  <!-- 8) Northing RMS -->
  <xsl:choose>
    <xsl:when test="WGS84/NorthingRMS and string(number(WGS84/NorthingRMS)) = string(number(WGS84/NorthingRMS))">
      <xsl:value-of select="format-number(number(WGS84/NorthingRMS), $DecPl3, 'Standard')"/>
    </xsl:when>
    <xsl:otherwise></xsl:otherwise>
  </xsl:choose>
  <xsl:text>,</xsl:text>

  <!-- 9) Elevation RMS -->
  <xsl:choose>
    <xsl:when test="WGS84/HeightRMS and string(number(WGS84/HeightRMS)) = string(number(WGS84/HeightRMS))">
      <xsl:value-of select="format-number(number(WGS84/HeightRMS) * $DistConvFactor, $DecPl3, 'Standard')"/>
    </xsl:when>
    <xsl:otherwise></xsl:otherwise>
  </xsl:choose>
  <xsl:text>,</xsl:text>

  <!-- 10) Lateral RMS
       (some workflows compute lateral RMS; if present in your XML, change the XPath) -->
  <xsl:choose>
    <xsl:when test="WGS84/LateralRMS and string(number(WGS84/LateralRMS)) = string(number(WGS84/LateralRMS))">
      <xsl:value-of select="format-number(number(WGS84/LateralRMS) * $DistConvFactor, $DecPl3, 'Standard')"/>
    </xsl:when>
    <xsl:otherwise></xsl:otherwise>
  </xsl:choose>
  <xsl:text>,</xsl:text>

  <!-- 11) Antenna height (leave blank if not present) -->
  <xsl:choose>
    <xsl:when test="AntennaHeight and string(number(AntennaHeight)) = string(number(AntennaHeight))">
      <xsl:value-of select="format-number(number(AntennaHeight) * $DistConvFactor, $DecPl3, 'Standard')"/>
    </xsl:when>
    <xsl:otherwise></xsl:otherwise>
  </xsl:choose>
  <xsl:text>,</xsl:text>

  <!-- 12) Antenna height units (default 'm' - change if you use feet) -->
  <xsl:text>m</xsl:text>
  <xsl:text>,</xsl:text>

  <!-- 13) Solution status (placeholder - change to appropriate XPath if present) -->
  <!-- Example: If your XML has WGS84/SolutionType you could use it here -->
  <xsl:choose>
    <xsl:when test="WGS84/SolutionType and string-length(normalize-space(WGS84/SolutionType)) &gt; 0">
      <xsl:value-of select="normalize-space(WGS84/SolutionType)"/>
    </xsl:when>
    <xsl:otherwise></xsl:otherwise>
  </xsl:choose>
  <xsl:text>,</xsl:text>

   <!-- 14) Averaging start (placeholder - change XPath if your XML contains a start time) -->
  <xsl:choose>
    <xsl:when test="AveragingStart and string-length(normalize-space(AveragingStart)) &gt; 0">
      <xsl:value-of select="normalize-space(AveragingStart)"/>
    </xsl:when>
    <xsl:otherwise></xsl:otherwise>
  </xsl:choose>
  <xsl:text>,</xsl:text>

  <!-- 15) Averaging end (placeholder) -->
  <xsl:choose>
    <xsl:when test="AveragingEnd and string-length(normalize-space(AveragingEnd)) &gt; 0">
      <xsl:value-of select="normalize-space(AveragingEnd)"/>
    </xsl:when>
    <xsl:otherwise></xsl:otherwise>
  </xsl:choose>

  <!-- End of record -->
  <xsl:text>&#10;</xsl:text>
</xsl:template>

</xsl:stylesheet>
