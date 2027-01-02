# Commandes try et proj, dans ~/.local/bin. dev-box lit aussi ce fichier :
# son dotarchy-sync y relève les lignes « curl -sL … -o ~/.local/bin/… »,
# garder cette forme.

function setup(){
    mkdir -p ~/.local/bin

    curl -sL https://raw.githubusercontent.com/c4software/try.sh/main/try.sh -o ~/.local/bin/try
    chmod +x ~/.local/bin/try

    curl -sL https://raw.githubusercontent.com/c4software/prj.sh/main/prj.sh -o ~/.local/bin/proj
    chmod +x ~/.local/bin/proj
}
