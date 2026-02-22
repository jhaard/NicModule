@{
    RootModule        = 'NicModule.psm1'
    ModuleVersion     = '1.0.0'
    Author            = 'Jörgen Hård'
    Description       = 'Interactive CLI-tool to quickliy configure and change IPv4-settings.'
    PowerShellVersion = '5.1'
    FunctionsToExport = @('Get-QuickNic')
}