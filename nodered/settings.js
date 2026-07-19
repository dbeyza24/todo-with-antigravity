module.exports = {
    // Node-RED editor'u /admin altina tasiyoruz;
    // boylece GET / rotasi kendi HTTP-in nodumuz icin bos kaliyor.
    httpAdminRoot: '/admin',

    // Custom HTTP node'larin root path'i
    httpNodeRoot: '/',

    // Flow dosyasi
    flowFile: 'flows.json',
    flowFilePretty: true,

    // Kullanici dizini (bu dosyanin bulundugu yer: nodered/)
    userDir: './',

    // Log seviyesi
    logging: {
        console: {
            level: 'info',
            metrics: false,
            audit: false
        }
    },

    // Editor baslik
    editorTheme: {
        page: {
            title: 'Todo App — Node-RED'
        },
        header: {
            title: 'Todo Node-RED'
        }
    }
}
