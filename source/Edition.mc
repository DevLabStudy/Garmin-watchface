import Toybox.Lang;

module Edition {
    function isPremium() as Boolean {
        return LicenseService.isPremium();
    }
}
