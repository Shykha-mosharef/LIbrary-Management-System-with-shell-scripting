#!/bin/bash

BOOK_FILE="books.txt"
LOG_FILE="logs.txt"

# Create files if not exist
[ ! -f "$BOOK_FILE" ] && touch "$BOOK_FILE"
[ ! -f "$LOG_FILE" ] && touch "$LOG_FILE"

clear_screen() {
    clear
}

add_book() {
    clear_screen
    echo "Enter Book ID:"
    read id
    echo "Enter Book Name:"
    read name
    echo "Enter Author:"
    read author
    echo "Enter Book Price:"
    read price
    echo "Enter Total Copies:"
    read total

    # Available copies initially = total copies
    echo "$id   | $name   | $author   | $price   | $total   | $total" >> $BOOK_FILE
    echo "Book added successfully!"
}

view_books() {
    clear_screen
    echo "----------- All Books -----------"
    echo "ID    | Name           | Author         | Price | Total | Available"
    cat $BOOK_FILE
    echo "---------------------------------"
}

search_book() {
    clear_screen
    echo "Enter Book ID to Search:"
    read id

    result=$(grep "^$id" $BOOK_FILE)

    if [ -z "$result" ]; then
        echo "Book not found!"
    else
        echo "Book found:"
        echo "$result"
    fi
}

delete_book() {
    clear_screen
    echo "Enter Book ID to Delete:"
    read id

    grep -v "^$id" $BOOK_FILE > temp.txt && mv temp.txt $BOOK_FILE
    echo "Book deleted successfully!"
}

issue_book() {
    clear_screen
    echo "Enter Book ID to Issue:"
    read id

    book_line=$(grep "^$id" $BOOK_FILE)

    if [ -z "$book_line" ]; then
        echo "Book not found!"
        return
    fi

    # Extract fields
    book_name=$(echo "$book_line" | cut -d '|' -f2 | xargs)
    author=$(echo "$book_line" | cut -d '|' -f3 | xargs)
    price=$(echo "$book_line" | cut -d '|' -f4 | xargs)
    total=$(echo "$book_line" | cut -d '|' -f5 | xargs)
    available=$(echo "$book_line" | cut -d '|' -f6 | xargs)

    # If no copies available
    if (( available <= 0 )); then
        echo "No copies available!"
        return
    fi

    echo "Enter Student ID:"
    read sid

    # Decrease available copies by 1
    new_available=$((available - 1))

    # Update book entry
    sed -i "s/^$id.*/$id | $book_name | $author | $price | $total | $new_available/" $BOOK_FILE

    # Log issuance
    echo "Taken | BookID: $id | $book_name | StudentID: $sid | Date: $(date)" >> $LOG_FILE

    echo "Book issued to Student $sid!"
}

return_book() {
    clear_screen
    echo "Enter Book ID to Return:"
    read id

    line=$(grep "^$id" $BOOK_FILE)

    if [ -z "$line" ]; then
        echo "Book not found!"
        return
    fi

    # Extract fields
    book_name=$(echo "$line" | cut -d '|' -f2 | xargs)
    author=$(echo "$line" | cut -d '|' -f3 | xargs)
    price=$(echo "$line" | cut -d '|' -f4 | xargs)
    total=$(echo "$line" | cut -d '|' -f5 | xargs)
    available=$(echo "$line" | cut -d '|' -f6 | xargs)

    echo "Enter Student ID (for log):"
    read sid

    # Increase available copies by 1 (max = total)
    if (( available < total )); then
        new_available=$((available + 1))
    else
        new_available=$available
    fi

    # Update book info
    sed -i "s/^$id.*/$id | $book_name | $author | $price | $total | $new_available/" $BOOK_FILE

    # Log return
    echo "Returned | BookID: $id | $book_name | StudentID: $sid | Date: $(date)" >> $LOG_FILE

    echo "Book returned successfully!"
}

view_log_history() {
    clear_screen
    echo "------ Log History Menu ------"
    echo "1. Books Taken by Students"
    echo "2. Returned Books List"
    echo "3. Back"
    echo "------------------------------"
    echo "Enter choice:"
    read log_choice

    case $log_choice in
        1)
            clear_screen
            echo "----- Books Taken by Students -----"
            grep "^Taken" $LOG_FILE
            echo "-----------------------------------"
            ;;
        2)
            clear_screen
            echo "----- Returned Books List -----"
            grep "^Returned" $LOG_FILE
            echo "--------------------------------"
            ;;
        3)
            return
            ;;
        *)
            echo "Invalid choice!"
            ;;
    esac

    echo "Press Enter to continue..."
    read
}

while true; do
    clear_screen
    echo "--------- Library Management System ---------"
    echo "1. Add Book"
    echo "2. View All Books"
    echo "3. Search Book"
    echo "4. Delete Book"
    echo "5. Issue Book"
    echo "6. Return Book"
    echo "7. Log History"
    echo "8. Exit"
    echo "---------------------------------------------"
    echo "Enter your choice:"

    read choice

    case $choice in
        1) add_book ;;
        2) view_books ;;
        3) search_book ;;
        4) delete_book ;;
        5) issue_book ;;
        6) return_book ;;
        7) view_log_history ;;
        8) echo "Exiting..."; exit ;;
        *) echo "Invalid choice!";;
    esac

    echo "Press Enter to continue..."
    read
done
